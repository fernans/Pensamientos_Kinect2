package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.ui.Mouse;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.geom.ColorTransform;
	import flash.media.Camera;
    import flash.media.Video;
	import flash.system.Capabilities;
	import fl.motion.Color;
	import flash.display.BlendMode;
	import flash.events.MouseEvent;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import flash.display.StageAlign;
	import flash.display.StageScaleMode;
	import flash.display.StageDisplayState;
	import flash.utils.Timer;
	import flash.events.TimerEvent;
	import flash.display.Loader;
	import flash.display.LoaderInfo;
	import flash.display.DisplayObject;
	CONFIG::DESKTOP{ 
		import flash.filesystem.File;
		import flash.filesystem.FileStream;
		import flash.filesystem.FileMode;
	}
	import flash.globalization.LocaleID;
	import flash.globalization.DateTimeFormatter;
	import flash.net.SharedObject;
	import com.greensock.TweenNano;
	import flash.text.TextField;
	import flash.net.Socket;
	import flash.events.ProgressEvent;
	
	///import com.as3nui.nativeExtensions.air.kinect.*;
	///import com.as3nui.nativeExtensions.air.kinect.events.*;
	///import com.as3nui.nativeExtensions.air.kinect.data.User;
	///import com.as3nui.nativeExtensions.air.kinect.data.SkeletonBone;
	///import com.as3nui.nativeExtensions.air.kinect.data.SkeletonJoint;
	
	import com.tastenkunst.airkinectv2.*;
	import flash.display.PixelSnapping;
	
	
	public class Bocadillos extends MovieClip {
		
		CONFIG::DESKTOP{ 
			// kinect
			///private var device:Kinect=null;
			private var device:KV2Manager=null;
		}
		var camara:Bitmap=null;
		var video:Video;
		var colors:Array=new Array();
		var globos:Vector.<Globo>=new Vector.<Globo>();
		var frases:Array=new Array();
		var frasesFondo:Array=new Array();
		var frasesSeguras:Array=new Array();
		var frasesSegurasFondo:Array=new Array();
		var frasesExternas:Boolean=false;
		var frasesExternasURL:String=null;
		var frasesExternasRegExp:RegExp=null;
		var frasesExternasLast:String="";
		var modoSeguro:Boolean=false;
		var teclaModoSeguro:String=null;
		var adornos:Vector.<Object>=new Vector.<Object>();
		var tiempofrase:Number=0;
		
		var camW:Number=1920;	// k1: 640 // k2:1920
		var camH:Number=1080;	// k1: 480 // k2:1080
		var camOffsetX:Number=0;
		var camOffsetY:Number=0;
		var camScaleW:Number=1;
		var camScaleH:Number=1;
		var modeCalibration:Boolean=false;
		var textCalibration:TextField=new TextField();
		
		var globoImagen:String=null;
		var globoText:Rectangle=new Rectangle(0,0,100,100);
		var globoPos:Rectangle=new Rectangle(0,0,100,100);
		var globoSmooth:Number=0;
		var globoDist:Number=0;
		var tiempoGlobo:Number=1000;
		
		var usuarios:Array=new Array();
		
		var showImagen:Boolean=false;
		var MAX_CANDIDATES:Number=5;
		var MAX_PLAYERS:Number=0;
		var MAX_GLOBOS:Number=Math.max(MAX_CANDIDATES,MAX_PLAYERS);
		var MODO_PLAYERS:Boolean=false;
		var offsetX:Number=0;
		var offsetY:Number=0;
		
		var ratonSimul:Boolean=false;
		var ratonLastX:Number=-1;
		var ratonLastY:Number=-1;
		
		var moscas:Array=new Array();
		
		var mostrarVideos:Boolean=false;
		var estadoVideos:Boolean=false;
		var timerNadie:Timer=null;
		var timerNadieTiempo:Number=5000;
		var listaVideos:Array=new Array();
		
		// log
		public var idCount:Number=0;
		public var actives:Number=0;
		public var so:SharedObject;
		
		// demo
		private var demoMode:Boolean=false;
		private var demo:MovieClip;
		
		
		public function Bocadillos() {
			// constructor code
			this.addEventListener(Event.ADDED_TO_STAGE, onPreInit);
			so=SharedObject.getLocal("count","/");
			if (!isNaN(so.data.count)) idCount=so.data.count;
		}
		
		public function appClosing(e:Event) {
			CONFIG::DESKTOP{ 
				if (device!=null) {
					device.stop();
					device=null;
					/*
					trace("finalizando kinect");
					device.stop();
					//device.removeEventListener(UserEvent.USERS_MASK_IMAGE_UPDATE, camUpdate);
					device.removeEventListener(CameraImageEvent.RGB_IMAGE_UPDATE, camRgbUpdate);
					//stage.removeEventListener(Event.ENTER_FRAME, camUpdate);
					device.removeEventListener(UserEvent.USERS_ADDED, playerEnters);
					device.removeEventListener(UserEvent.USERS_REMOVED, playerExits);
					device.dispose();
					//*/
				}
			}
		}
		
		public function onPreInit(e:Event) {
			registroOk();
			return;
			// Comprobar Registro
			import com.cubensis.registro.PanelRegistro;
			var pr:PanelRegistro=new PanelRegistro(); // sin dias limite (limite dias, dejar mouseVisible a la salida, autoRemoveChild)
			pr.addEventListener(Event.COMPLETE, this.registroOk);
			this.addChild(pr);
		}
		
		public function registroOk(e:Event=null) {
			var config:URLLoader=new URLLoader();
			config.addEventListener(Event.COMPLETE, parseXml);
			config.load(new URLRequest("config.xml"));
		}
		
		public function parseXml(e:Event) {
			trace("parseXML");
			var doc:XMLDocument=new XMLDocument((e.target as URLLoader).data);
			var node:XMLNode=doc.firstChild;
			if (node!=null && node.localName.toLocaleLowerCase()=="config") node=node.firstChild;
			while (node!=null) {
				if (node.localName!=null) {
					if (node.localName.toLocaleLowerCase()=="camera") {
						if (!isNaN(Number(node.attributes.w))) camW=Number(node.attributes.w);
						if (!isNaN(Number(node.attributes.h))) camH=Number(node.attributes.h);
					}
					if (node.localName.toLocaleLowerCase()=="calibration") {
						if (!isNaN(Number(node.attributes.w))) this.camScaleW=Number(node.attributes.w);
						if (!isNaN(Number(node.attributes.h))) this.camScaleH=Number(node.attributes.h);
						if (!isNaN(Number(node.attributes.x))) this.camOffsetX=Number(node.attributes.x);
						if (!isNaN(Number(node.attributes.y))) this.camOffsetY=Number(node.attributes.y);
					}
					if (node.localName.toLocaleLowerCase()=="metodo") {
						var defaultMax:Number=5;
						if (!isNaN(Number(node.attributes.max))) defaultMax=Number(node.attributes.max);
						var defaultPlayers:Boolean=true;
						MODO_PLAYERS=defaultPlayers;
						if (defaultPlayers) {
							MAX_PLAYERS=defaultMax;
							MAX_CANDIDATES=defaultMax;
						} else {
							MAX_PLAYERS=0;
							MAX_CANDIDATES=defaultMax;
						}
						MAX_GLOBOS=Math.max(MAX_CANDIDATES,MAX_PLAYERS);
						if (!isNaN(Number(node.attributes.x))) offsetX=Number(node.attributes.x);
						if (!isNaN(Number(node.attributes.y))) offsetY=Number(node.attributes.y);
						if (!isNaN(Number(node.attributes.tiempo))) tiempoGlobo=Number(node.attributes.tiempo)*1000;
					}
					if (node.localName.toLocaleLowerCase()=="suavizado") {
						if (!isNaN(Number(node.attributes.dist))) globoDist=Number(node.attributes.dist);
						if (!isNaN(Number(node.attributes.value))) globoSmooth=Number(node.attributes.value);
					}
					if (node.localName.toLocaleLowerCase()=="frases") {
						globoImagen=node.attributes.imagen;
						frasesOrdenadas=((node.attributes.orden as String).toLocaleLowerCase()=="true");
						if (!isNaN(Number(node.attributes.tiempo))) tiempofrase=Number(node.attributes.tiempo)*1000;
						if (!isNaN(Number(node.attributes.x))) globoPos.x=Number(node.attributes.x);
						if (!isNaN(Number(node.attributes.y))) globoPos.y=Number(node.attributes.y);
						if (!isNaN(Number(node.attributes.w))) globoPos.width=Number(node.attributes.w);
						if (!isNaN(Number(node.attributes.h))) globoPos.height=Number(node.attributes.h);
						if (!isNaN(Number(node.attributes.textx))) globoText.x=Number(node.attributes.textx);
						if (!isNaN(Number(node.attributes.texty))) globoText.y=Number(node.attributes.texty);
						if (!isNaN(Number(node.attributes.textw))) globoText.width=Number(node.attributes.textw);
						if (!isNaN(Number(node.attributes.texth))) globoText.height=Number(node.attributes.texth);
						var nodeFrase:XMLNode=node.firstChild;
						while (nodeFrase!=null) {
							if (nodeFrase.localName!=null && nodeFrase.localName.toLocaleLowerCase()=="frase") {
								var fr:String=nodeFrase.childNodes.join("");
								// if (fr.length>0)
								frases.push(fr);
								var frImagen=null;
								if (nodeFrase.attributes.imagen!=null) frImagen=nodeFrase.attributes.imagen;
								frasesFondo.push(frImagen);
							}
							nodeFrase=nodeFrase.nextSibling;
						}
					}
					if (node.localName.toLocaleLowerCase()=="frasesseguras") {
						if (node.attributes.tecla!=null) this.teclaModoSeguro=String(node.attributes.tecla).toLocaleLowerCase();
						var nodeFraseS:XMLNode=node.firstChild;
						while (nodeFraseS!=null) {
							if (nodeFraseS.localName!=null && nodeFraseS.localName.toLocaleLowerCase()=="frase") {
								var frs:String=nodeFraseS.childNodes.join("");
								// if (frs.length>0) 
								frasesSeguras.push(frs);
								var frImagen=null;
								if (nodeFraseS.attributes.imagen!=null) frImagen=nodeFraseS.attributes.imagen;
								frasesSegurasFondo.push(frImagen);
							}
							nodeFraseS=nodeFraseS.nextSibling;
						}
					}
					if (node.localName.toLocaleLowerCase()=="frasesexternas") {
						trace("___ frases externas ___");
						if (node.attributes.url!=null) this.frasesExternasURL=String(node.attributes.url);
						trace("URL="+this.frasesExternasURL);
						var regexp:String=node.childNodes[1].nodeValue;
						trace("RegExp = "+regexp);
						if (this.frasesExternasURL!=null && regexp!=null) {
							this.frasesExternasRegExp=new RegExp(regexp);
							if (this.frasesExternasRegExp!=null) this.frasesExternas=true;
						}
						trace("___ ______ ________ ___");
					}
					if (node.localName.toLocaleLowerCase()=="adornos") {
						var nodeAdorno:XMLNode=node.firstChild;
						while (nodeAdorno!=null) {
							if (nodeAdorno.localName!=null && nodeAdorno.localName.toLocaleLowerCase()=="adorno") {
								var offset:Rectangle=new Rectangle(0,0,100,100);
								var img:String=nodeAdorno.attributes.imagen;
								if (!isNaN(Number(nodeAdorno.attributes.x))) offset.x=Number(nodeAdorno.attributes.x);
								if (!isNaN(Number(nodeAdorno.attributes.y))) offset.y=Number(nodeAdorno.attributes.y);
								if (!isNaN(Number(nodeAdorno.attributes.w))) offset.width=Number(nodeAdorno.attributes.w);
								if (!isNaN(Number(nodeAdorno.attributes.h))) offset.height=Number(nodeAdorno.attributes.h);
								var smooth:Number=0;
								if (!isNaN(Number(nodeAdorno.attributes.value))) smooth=Number(nodeAdorno.attributes.value);
								
								var o:Object=new Object();
								o.img=img;
								o.offset=offset;
								o.smooth=smooth;
								adornos.push(o);
							}
							nodeAdorno=nodeAdorno.nextSibling;
						}
					}
					
					if (node.localName.toLocaleLowerCase()=="videos") {
						mostrarVideos=true; // si E la etiqueta "videos"... se mostraran
						if (!isNaN(Number(node.attributes.tiempo))) timerNadieTiempo=Number(node.attributes.tiempo)*1000;
						var nodeVideo:XMLNode=node.firstChild;
						while (nodeVideo!=null) {
							if (nodeVideo.localName!=null && nodeVideo.localName.toLocaleLowerCase()=="video") {
								var url:String=nodeVideo.attributes.url;
								if (url!=null) {
									listaVideos.push(url)
								}
							}
							nodeVideo=nodeVideo.nextSibling;
						}
					}
					if (node.localName.toLocaleLowerCase()=="mosca") {
						if (node.attributes.imagen!=null) moscas.push(node.attributes.imagen);
					}
				} // node name not null
				node=node.nextSibling;
			}
			onInit(null);
		}
		
		public function onInit(e:Event) {
			stage.align=StageAlign.TOP_LEFT;
			stage.scaleMode=StageScaleMode.NO_BORDER; // escala proporcional (comiendose area)
			//stage.scaleMode=StageScaleMode.EXACT_FIT; // escala non-proportional
			if (!Capabilities.isDebugger) {
				CONFIG::DESKTOP{ stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE; }
				Mouse.hide();
			}
			
			stage.addEventListener(KeyboardEvent.KEY_DOWN, key);
			
			stage.addEventListener(MouseEvent.MOUSE_DOWN, mouseDown);
			stage.addEventListener(MouseEvent.MOUSE_UP, mouseUp);
			stage.addEventListener(MouseEvent.MOUSE_MOVE, mouseMove);
			
			CONFIG::DESKTOP{ this.addEventListener(Event.CLOSING, appClosing, false, 0, true); }
			
			
			
				// Kinect v2 Init
				device=new KV2Manager();
				var settings:KV2Config=new KV2Config();
					settings.enableColorFrame = true;
					settings.enableBodyFrame = true;
				var started:int = device.start(settings);
				if (started == KV2Code.OK) {
					trace("Kinect2 iniciada");
				} else {
					trace("no kinect2");
					device=null;
				}
				// kinect 2 siempre usa la misma resolucion
				this.camW=1920; this.camH=1080;
				this.addEventListener(Event.ENTER_FRAME, frame);

				
				/*
				if (Kinect.isSupported()) {
					trace("Iniciando Kinect...");
					device=Kinect.getDevice();
					var settings:KinectSettings=new KinectSettings();
					settings.rgbEnabled=true;
					settings.rgbResolution=new Point(this.camW,this.camH);
					//settings.userMaskEnabled=true;
					//settings.userMaskResolution=new Point(640/(2*fer_escalar), 480/(2*fer_escalar)); // mitad que color
				
					device.addEventListener(CameraImageEvent.RGB_IMAGE_UPDATE, camRgbUpdate);
					//device.addEventListener(UserEvent.USERS_MASK_IMAGE_UPDATE, camMaskUpdate);
					
					settings.skeletonEnabled=true;
					
					device.addEventListener(UserEvent.USERS_ADDED, playerEnters);
					device.addEventListener(UserEvent.USERS_REMOVED, playerExits);
					device.start(settings);
					trace("Kinect iniciada");
				} else {
					trace("no kinect");
					this.addEventListener(Event.ENTER_FRAME, frame);
				}	
				//*/
				// inicializacion kinect completada

			
			// colores para candidatos
			for (var i:int=0;i<MAX_GLOBOS;i++) {
				colors.push(new Color(Math.random(),Math.random(),Math.random()));
			}
			
			// video init
			///camara = new Bitmap(new BitmapData(camW,camH),"auto",true);
			// camera from kinect
			if (device!=null) camara = new Bitmap(device.colorFrameBmd, PixelSnapping.AUTO, true);
			
			camara.width=stage.stageWidth; // ajustar al ancho
			camara.scaleY=camara.scaleX; // ampliar manteniendo proporciones
			//camara.scaleX*=-1; // mirror horizontal
			//camara.x+=camara.width; // desplazar alinear a derecha
			addChild(camara);

			//*
			// Globos
			MAX_GLOBOS=20;
			for (var gi:int=0;gi<this.MAX_GLOBOS;gi++) {
				var g:Globo=new Globo(tiempoGlobo, tiempofrase);
				g.setFondo(globoImagen, globoPos, globoText);
				g.setSmooth(globoSmooth, globoDist);
				// adornos (de cada globo)		
				for each (var o:Object in adornos) {
					var adorno:Adorno=new Adorno();
					adorno.setFondo(o.img,o.offset);
					adorno.setSmooth(o.smooth);
					g.addAdorno(adorno);
					this.addChild(adorno);
				}
				globos.push(g);
				this.addChild(g);
			}
			//*/

			
			if (mostrarVideos) {
				timerNadie=new Timer(timerNadieTiempo);
				timerNadie.addEventListener(TimerEvent.TIMER, timerNadieComplete);
			}
			
			// Moscas
			for (var mi:int=0;mi<this.moscas.length;mi++) {
				var moscaurl:String=moscas[mi] as String;
				if (moscaurl!=null) {
					var moscaLoader:Loader=new Loader();
					moscaLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, moscaScale);
					moscaLoader.load(new URLRequest(moscaurl));
					this.addChild(moscaLoader);
				}
			}
			
			// demo
			if (this.demoMode) {
				demo=new Demo();
				demo.x=stage.stageWidth*0.5;
				demo.y=stage.stageHeight*0.5;
				this.addChild(demo);
			}
		}
		
		public function moscaScale(e:Event) {
			var li:LoaderInfo=(e.target as LoaderInfo);
			if (li!=null) {
				var l:Loader=li.loader;
				if (l!=null) {
					var c:DisplayObject=l.content;
					if (c!=null) {
						c.width=stage.stageWidth;
						c.height=stage.stageHeight;
						var b:Bitmap=(c as Bitmap);
						if (b!=null) b.smoothing=true;
					}
				}
			}
		}
		
		public function key(e:KeyboardEvent) {
			if (e.keyCode==Keyboard.SPACE) {
				if (e.ctrlKey) {
					this.modeCalibration=!this.modeCalibration;
					if (this.modeCalibration) {
						// entrar
						this.addChild(this.textCalibration);
					} else {
						// salir
						this.removeChild(this.textCalibration);
					}
				}
			}
			if (this.modeCalibration) {
				var step:Number=0.1;
				if (e.shiftKey) step=step*0.1; // precision
				if (e.ctrlKey) { // offset
					step=step*100; // precision (10..1)
					if (e.keyCode==Keyboard.RIGHT) this.camOffsetX+=step;
					if (e.keyCode==Keyboard.LEFT) this.camOffsetX-=step;
					if (e.keyCode==Keyboard.DOWN) this.camOffsetY+=step;
					if (e.keyCode==Keyboard.UP) this.camOffsetY-=step;
				} else { // scale
					if (e.keyCode==Keyboard.RIGHT) this.camScaleW+=step;
					if (e.keyCode==Keyboard.LEFT) this.camScaleW-=step;
					if (e.keyCode==Keyboard.DOWN) this.camScaleH+=step;
					if (e.keyCode==Keyboard.UP) this.camScaleH-=step;
				}
				showTextCalibration();
			}
			if (e.keyCode==Keyboard.BACKSPACE && e.ctrlKey) {
				// reiniciar cuenta
				so.data.count=0; idCount=0;
				so.flush();
			}
			CONFIG::DESKTOP{
				if (e.keyCode==Keyboard.ESCAPE) {
					 stage.nativeWindow.close();
				}
			}
			if (this.teclaModoSeguro!=null && e.charCode==this.teclaModoSeguro.charCodeAt()) {
				// cambiar modo seguro
				this.modoSeguro=!this.modoSeguro;
				trace("cambio modo seguro:"+this.modoSeguro);
				// mostrar destello
				var sign:MovieClip;
				sign=((this.modoSeguro)?(new signOn()):(new signOff()));
				sign.alpha=1;
				this.addChild(sign);
				TweenNano.to(sign,1,{alpha:0, onComplete:this.removeChild, onCompleteParams:[sign]});
			}
		}
		
		public function showTextCalibration() {
			this.textCalibration.background=true;
			this.textCalibration.backgroundColor=0xFFFFFF;
			this.textCalibration.text="W:"+this.camScaleW.toFixed(2)+"   H:"+this.camScaleH.toFixed(2);
			this.textCalibration.text=this.textCalibration.text+"\nX:"+this.camOffsetX.toFixed(0)+"   Y:"+this.camOffsetY.toFixed(0);
		}
		
		
		/*
		public function playerEnters(event:UserEvent=null) {
			for each (var u:User in event.users) {
				this.usuarios[u.userID]=u;
				trace("enter: "+u.userID);
			}
		}
		
		public function playerExits(event:UserEvent=null) {
			for each (var u:User in event.users) {
				this.usuarios[u.userID]=null;
				//this.globos[u.userID]=null;
				trace("exits: "+u.userID);
			}
		}
		//*/
		
		public function GetHead(b:KV2Body):Point {
			var joints:Vector.<KV2Joint>=b.joints;
			for (var i:int=0; i<joints.length; i++) {
				if (joints[i].jointType==KV2Joint.JointType_Head) {
					return joints[i].colorSpacePoint;
				}
			}
			return new Point();
		}
		
		public function frame(e:Event) {
			camRgbUpdate();
		}
		//public function camRgbUpdate(e:CameraImageEvent=null) {
		public function camRgbUpdate() {
			// modo Kinect		
			if (device!=null) {
				var code:int;
			
				device.updateImages();
				code=device.updateBodies();
				var bodies : Vector.<KV2Body> = device.bodies; 
				for(var i:int = 0, l:int = bodies.length; i < l; ++i) {
					var body:KV2Body = bodies[i];
					// If a body got tracked:
					if (body.tracked) {
						this.usuarios[i]=body;
					} else this.usuarios[i]=null;
				}
			}
			///if (e!=null)	camara.bitmapData=e.imageData.clone(); // muestro la ultima imagen recibida

			var hayAlguien:Boolean=false;
			var g:Globo=null;			
			// MODO PLAYERS
			//for (var p:int=0;p<this.MAX_GLOBOS;p++) {
			for (var p:int=0;p<this.globos.length;p++) {
				g=globos[p];
				if (g!=null) {
					//trace("  check ["+p+"] = "+usuarios[p]);
					// inactivo si (usuario[p] no existe) y (no (estoy simulando y ultimo p))
					if ( ((usuarios[p] as KV2Body)==null) && !(ratonSimul && p==(this.globos.length-1)) ) {
					///if ( ((usuarios[p] as User)==null) && !(ratonSimul && p==(this.globos.length-1)) ) {
					//if ((!(ratonSimul && p==(this.globos.length-1))) ) { 
							//if (device==null || (usuarios[p] as User)==null) g.update(false);
							//if ((ob==null || !ob.isAlive() || ob.getSkeleton(p)==-1)) g.update(false);
							// no visible (no skeleton)
							// candidato inactivo
							g.update(false);
					}
					//} else {
					// activo si (simulando y ultimo p) o (usuario[p] existe)
					if ( ((usuarios[p] as KV2Body)!=null) || (ratonSimul && p==(this.globos.length-1)) ) {
					///if ( ((usuarios[p] as User)!=null) || (ratonSimul && p==(this.globos.length-1)) ) {
						// buscar posicion
						var pos:Point=null;
						if (ratonSimul && p==(this.globos.length-1)) {
							pos=new Point();
							// pasar a canonicas
							pos.x=(ratonLastX/stage.stageWidth);
							pos.y=(ratonLastY/stage.stageHeight);
						} else {
							CONFIG::DESKTOP{ 
								pos=GetHead(usuarios[p] as KV2Body);
								///pos=(usuarios[p] as User).head.position.rgb;
								//pos=ob.getJointPosition(p,ob.JointID_head,false);
								if (pos.x>1 && pos.y>1) {
									// pasar a canonicas
									pos.x=pos.x/this.camW;
									pos.y=pos.y/this.camH;
								}
							}
						}
						if (pos!=null) {
							// pasar a pantalla
							var pgx:Number=(pos.x*camara.width)+offsetX;
							var pgy:Number=(pos.y*camara.height)+offsetY;
							pgx=pgx*this.camScaleW+this.camOffsetX;
							pgy=pgy*this.camScaleH+this.camOffsetY;
							g.updatePos(pgx,pgy);
						}
						// candidato activo
						g.update(true);
						hayAlguien=true;
						/*
						CONFIG::DESKTOP{ 
							// mostrar esqueletos
							if (ob!=null && showImagen) {
								var circulo:MovieClip=new MovieClip();
								for (var jointId:int=1;jointId<=25;jointId++) { 
									var jointpos:Object=ob.getJointPosition(p,jointId,false);
									if (jointpos!=null) {
										circulo.graphics.clear();
										circulo.graphics.lineStyle(1,(colors[p] as Color).color,1);
										circulo.graphics.drawCircle((imagen.width/imagen.scaleX)-jointpos.x,+jointpos.y,5);
										imagen.bitmapData.draw(circulo,null,null,BlendMode.LAYER);
									}
								}
							} // mostrar esqueletos
						}
						//*/
					} // activo
				} // existe globo
			} // por cada globo
			
			// mostrar videos (cuando no hay nadie)
			if (mostrarVideos) {
				if (hayAlguien) {
					if (estadoVideos) {
						// salir de videos (volver a camara)
						estadoVideos=false;
						camara.visible=true;
					} else timerNadie.stop();
				} else {
					if (!timerNadie.running) {
						// no hay nadie... esperar a entrar en videos
						timerNadie.reset();
						timerNadie.start();
					}
				}
			}
			
		} // frame
		
		public var lastFrase:Number=-1;
		public var frasesOrdenadas:Boolean=false;
		// public function getNewTexto():String {
		public function getNewTexto(tf:TextField):String {
			var imagenFondo:String=null;
			tf.htmlText="";
			if (this.frasesExternas) {
				var l:FURLLoader=new FURLLoader();
				l.customData=tf;
				l.addEventListener(Event.COMPLETE, fraseExternaReceived);
				l.load(new URLRequest(frasesExternasURL));
			} else {
				var resultado:String="";
				lastFrase++;
				if (this.modoSeguro && this.frasesSeguras.length>0) {
					if (lastFrase>=frasesSeguras.length) lastFrase=0;
					if (!frasesOrdenadas) lastFrase=Math.floor(Math.random()*frasesSeguras.length);
					resultado=(frasesSeguras[lastFrase] as String);
					imagenFondo=(frasesSegurasFondo[lastFrase] as String);
				} else {
					if (lastFrase>=frases.length) lastFrase=0;
					if (!frasesOrdenadas) lastFrase=Math.floor(Math.random()*frases.length);
					resultado=(frases[lastFrase] as String);
					imagenFondo=(frasesFondo[lastFrase] as String);
				}
				tf.htmlText="<p>"+resultado+"</p>";
			}
			return imagenFondo;
		}
		
		public function fraseExternaReceived(e:Event) {
			var l:FURLLoader=(e.target as FURLLoader);
			//trace("frasesExternalReceived: \n"+l.data);
			// pasar por la RegExp (frasesExternasRegExp);
			var resultado:String="-none-";
			var r:Object=this.frasesExternasRegExp.exec(l.data);
			resultado=r[0];
			/*
			trace("---------------");
			while (r!=null) {
				resultado=r[0];
				trace("resultado: "+resultado);
				r=this.frasesExternasRegExp.exec(l.data);
			}
			//*/
			// asignar resultado
			trace("GOT: "+resultado);
			var tf:TextField=l.customData as TextField;
			tf.htmlText="<p>"+resultado+"</p>";
		}
		
		public function mouseDown(e:MouseEvent) {
			ratonSimul=true;
			mouseMove(e);
		}
		public function mouseUp(e:MouseEvent) {
			ratonSimul=false;
		}
		public function mouseMove(e:MouseEvent) {
			if (ratonSimul) {
				ratonLastX=e.stageX;
				ratonLastY=e.stageY;
			}
		}
		
		public function timerNadieComplete(e:Event=null) {
			if (!this.estadoVideos) {
				// entrar en videos
				this.estadoVideos=true;
				camara.visible=false;
			}
			timerNadie.reset();
			timerNadie.stop();
		}
		
		public function logOn(id:Number=NaN) {
			if (!isNaN(id)) {
				actives++;
				//log("ENTER id:"+id+" (actives:"+actives+")");
				log(id+'; "ENTER"; '+actives);
			}
		}
		
		public function logOff(id:Number=NaN) {
			if (!isNaN(id)) {
				actives--;
				//log("LEAVE id:"+id+" (actives:"+actives+")");
				log(id+'; "LEAVE"; '+actives);
			}
		}
		
		public function getNewId():Number {
			idCount++;
			// guardar cuenta
			so.data.count=idCount;
			so.flush();
			return idCount;
		}
		
		public function log (text : String, clear : Boolean = false) : void
		{
			trace("Log: "+text);
			CONFIG::DESKTOP{ 
				var file : File = File.documentsDirectory.resolvePath("Bocadillos_stadistics.log");
				//var file : File = File.desktopDirectory.resolvePath("Stadistics.log");
				var fileMode : String = (clear ? FileMode.WRITE : FileMode.APPEND);
			
				var fileStream : FileStream = new FileStream ();
				fileStream.open (file, fileMode);
			
				var date:Date=new Date();
				var dateformat:DateTimeFormatter=new DateTimeFormatter(LocaleID.DEFAULT,"short");
				var dateString:String=dateformat.format(date);
				
				fileStream.writeMultiByte (dateString+"; "+text+"\r\n", File.systemCharset);
				//fileStream.writeMultiByte (dateString+" >> "+text + "\r\n", File.systemCharset);
				fileStream.close ();
			}
		} 
		
	} // class
} // package
