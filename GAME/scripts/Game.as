package
{
   import Box2D.Common.Math.b2Vec2;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.media.SoundChannel;
   import flash.media.SoundMixer;
   import flash.media.SoundTransform;
   import flash.net.SharedObject;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.system.ApplicationDomain;
   import flash.system.LoaderContext;
   import flash.system.Security;
   import flash.text.TextFieldAutoSize;
   import flash.ui.ContextMenu;
   import flash.ui.Keyboard;
   import flash.utils.getTimer;
   
   public class Game extends MovieClip
   {
      
      public var AssetHolder:MovieClip;
      
      private var devKey:String = "58ed9291d1ecd75f3f9fd080499bd970";
      
      private var gameKey:String = "forest-temple";
      
      internal var agi:*;
      
      internal var Teaser:*;
      
      internal var lc:*;
      
      internal var m_level:level;
      
      internal var m_timer:Watch;
      
      internal var m_muter:Muter;
      
      internal var m_pauseMenu:PauseMenu;
      
      internal var m_mainMenu:MainMenu;
      
      internal var m_introMenu:IntroMenu;
      
      internal var m_fps:FPSCounter;
      
      internal var m_transition:Trans;
      
      internal var window:b2Vec2;
      
      internal var currentsize:b2Vec2;
      
      internal var zoom:* = 1;
      
      internal var vzoom:* = 0;
      
      internal var cur_type:Number;
      
      internal var cur_lev:Number;
      
      internal var cur_node:Number;
      
      internal var The_cookie:SharedObject;
      
      internal var Translation:Array;
      
      internal var Adjacencies:Array;
      
      internal var TimeTable:Array;
      
      internal var NewsArray:Array;
      
      internal var NavisSound:Navis_Sound;
      
      internal var NavisChannel:SoundChannel;
      
      internal var OverSound:Over_Sound;
      
      internal var MusicChannel:SoundChannel;
      
      internal var MenuSound:Menu_Sound;
      
      internal var AdvSound:Adv_Sound;
      
      internal var SpeedSound:Speed_Sound;
      
      internal var PlayingMusic:Boolean;
      
      internal var instr:*;
      
      internal var hisc:*;
      
      internal var h:*;
      
      internal var crd:*;
      
      internal var FinishSound1:Finish1;
      
      internal var FinishSound2:Finish2;
      
      internal var Muted:Boolean;
      
      internal var score:* = 0;
      
      internal var nameAG:*;
      
      internal var lang:* = 2;
      
      public function Game()
      {
         super();
         addFrameScript(0,this.frame1);
         var _loc1_:ContextMenu = new ContextMenu();
         _loc1_.hideBuiltInItems();
         contextMenu = _loc1_;
         this.CreatePreloader();
      }
      
      public function GameReady() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         this.gotoAndStop(3);
         var _loc3_:String = this.loaderInfo.loaderURL;
         if(_loc3_.indexOf("friv.com") < 0 && _loc3_.indexOf("playpip.com") < 0 && _loc3_.indexOf("funo.com") < 0)
         {
         }
         this.Muted = false;
         this.Translation = new Array("1_1","1_2","3_1","1_3","1_4","3_2","2_1","1_5","1_6","1_7","2_2","3_3","2_3","3_5","1_13","3_6","2_4","1_14","1_16","2_5","1_15","1_17","2_6","1_10","1_11","3_4","2_7","1_12","2_8","1_8","1_9","2_9");
         this.TimeTable = new Array(80,60,28,50,50,20,70,70,47,60,60,40,80,33,145,60,85,75,90,120,50,100,90,80,70,21,55,48,85,55,60,90);
         this.NewsArray = new Array(false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false);
         var _loc4_:ContextMenu = new ContextMenu();
         _loc4_.hideBuiltInItems();
         this.NavisSound = new Navis_Sound();
         this.OverSound = new Over_Sound();
         this.The_cookie = SharedObject.getLocal("FBCookie");
         trace("The_cookie");
         trace(this.The_cookie);
         this.MenuSound = new Menu_Sound();
         this.AdvSound = new Adv_Sound();
         this.SpeedSound = new Speed_Sound();
         if(this.The_cookie.data.stats == undefined)
         {
            this.The_cookie.data.submited = false;
            this.The_cookie.data.stats = new Array(32);
            this.The_cookie.data.times = new Array(32);
            this.The_cookie.data.timesString = new Array(32);
            _loc1_ = 0;
            while(_loc1_ < 32)
            {
               this.The_cookie.data.stats[_loc1_] = -1;
               this.The_cookie.data.times[_loc1_] = 0;
               this.The_cookie.data.timesString[_loc1_] = "";
               _loc1_++;
            }
            this.The_cookie.data.stats[0] = 0;
         }
         this.Adjacencies = new Array(32);
         var _loc5_:* = 0;
         while(_loc5_ < 32)
         {
            this.Adjacencies[_loc5_] = new Array(32);
            _loc2_ = 0;
            while(_loc2_ < 32)
            {
               this.Adjacencies[_loc5_][_loc2_] = 0;
               _loc2_++;
            }
            _loc5_++;
         }
         this.Adjacencies[0][1] = 1;
         this.Adjacencies[1][2] = 1;
         this.Adjacencies[2][3] = 1;
         this.Adjacencies[3][4] = 1;
         this.Adjacencies[3][7] = 1;
         this.Adjacencies[3][13] = 1;
         this.Adjacencies[3][23] = 1;
         this.Adjacencies[3][29] = 1;
         this.Adjacencies[4][5] = 1;
         this.Adjacencies[5][6] = 1;
         this.Adjacencies[7][8] = 1;
         this.Adjacencies[8][9] = 1;
         this.Adjacencies[8][11] = 1;
         this.Adjacencies[9][10] = 1;
         this.Adjacencies[11][12] = 1;
         this.Adjacencies[13][14] = 1;
         this.Adjacencies[13][17] = 1;
         this.Adjacencies[13][20] = 1;
         this.Adjacencies[14][15] = 1;
         this.Adjacencies[15][16] = 1;
         this.Adjacencies[17][18] = 1;
         this.Adjacencies[18][19] = 1;
         this.Adjacencies[20][21] = 1;
         this.Adjacencies[21][22] = 1;
         this.Adjacencies[23][24] = 1;
         this.Adjacencies[24][25] = 1;
         this.Adjacencies[24][27] = 1;
         this.Adjacencies[25][26] = 1;
         this.Adjacencies[27][28] = 1;
         this.Adjacencies[29][30] = 1;
         this.Adjacencies[30][31] = 1;
         _loc5_ = 0;
         while(_loc5_ < 32)
         {
            _loc2_ = 0;
            while(_loc2_ < 32)
            {
               if(this.Adjacencies[_loc5_][_loc2_] == 1)
               {
                  this.Adjacencies[_loc2_][_loc5_] = 1;
               }
               _loc2_++;
            }
            _loc5_++;
         }
         this.CreateIntroMenu();
      }
      
      public function CreatePreloader() : *
      {
         var _loc1_:* = new PreLoader(this);
         this.addChild(_loc1_);
      }
      
      public function CreateTeaser() : *
      {
         this.lang = 1;
         this.GameReady();
      }
      
      public function TeaserClick(param1:MouseEvent) : *
      {
         var _loc2_:URLRequest = new URLRequest("http://www.minijuegos.com");
         navigateToURL(_loc2_,"_blank");
      }
      
      public function TeaserOut() : *
      {
         this.removeChild(this.Teaser);
         this.ChooseLang();
      }
      
      public function ChooseLang() : *
      {
         this.lc = new LangChoose();
         this.addChild(this.lc);
         this.lc.l1.txt.text = "Español";
         this.lc.l2.txt.text = "English";
         this.lc.l1.addEventListener(MouseEvent.MOUSE_DOWN,this.LangChosen1);
         this.lc.l2.addEventListener(MouseEvent.MOUSE_DOWN,this.LangChosen2);
      }
      
      public function LangChosen1(param1:*) : *
      {
         this.lang = 2;
         this.removeChild(this.lc);
         this.GameReady();
      }
      
      public function LangChosen2(param1:*) : *
      {
         this.lang = 1;
         this.removeChild(this.lc);
         this.GameReady();
      }
      
      public function MoreGames(param1:MouseEvent) : *
      {
         var _loc2_:URLRequest = new URLRequest("http://www.minijuegos.com");
         navigateToURL(_loc2_,"_blank");
      }
      
      internal function StartGameBtn(param1:MouseEvent) : *
      {
         var _loc2_:Number = NaN;
         this.PlayingMusic = false;
         this.MusicChannel.stop();
         new Pusher_Sound().play(0,1);
         var _loc3_:* = param1.target.name.charAt(2);
         if(param1.target.name.length == 5)
         {
            _loc2_ = Number(param1.target.name.charAt(4));
         }
         else
         {
            _loc2_ = parseInt(param1.target.name.charAt(4) + param1.target.name.charAt(5));
         }
         trace(_loc3_ + " " + _loc2_);
         switch(_loc3_ + "_" + _loc2_)
         {
            case "1_1":
               this.cur_node = 1;
               break;
            case "1_2":
               this.cur_node = 2;
               break;
            case "3_1":
               this.cur_node = 3;
               break;
            case "1_3":
               this.cur_node = 4;
               break;
            case "1_4":
               this.cur_node = 5;
               break;
            case "3_2":
               this.cur_node = 6;
               break;
            case "2_1":
               this.cur_node = 7;
               break;
            case "1_5":
               this.cur_node = 8;
               break;
            case "1_6":
               this.cur_node = 9;
               break;
            case "1_7":
               this.cur_node = 10;
               break;
            case "2_2":
               this.cur_node = 11;
               break;
            case "3_3":
               this.cur_node = 12;
               break;
            case "2_3":
               this.cur_node = 13;
               break;
            case "3_5":
               this.cur_node = 14;
               break;
            case "1_13":
               this.cur_node = 15;
               break;
            case "3_6":
               this.cur_node = 16;
               break;
            case "2_4":
               this.cur_node = 17;
               break;
            case "1_14":
               this.cur_node = 18;
               break;
            case "1_16":
               this.cur_node = 19;
               break;
            case "2_5":
               this.cur_node = 20;
               break;
            case "1_15":
               this.cur_node = 21;
               break;
            case "1_17":
               this.cur_node = 22;
               break;
            case "2_6":
               this.cur_node = 23;
               break;
            case "1_10":
               this.cur_node = 24;
               break;
            case "1_11":
               this.cur_node = 25;
               break;
            case "3_4":
               this.cur_node = 26;
               break;
            case "2_7":
               this.cur_node = 27;
               break;
            case "1_12":
               this.cur_node = 28;
               break;
            case "2_8":
               this.cur_node = 29;
               break;
            case "1_8":
               this.cur_node = 30;
               break;
            case "1_9":
               this.cur_node = 31;
               break;
            case "2_9":
               this.cur_node = 32;
         }
         this.cur_type = _loc3_;
         this.cur_lev = _loc2_;
         this.NewsArray[this.cur_node - 1] = false;
         this.m_mainMenu.StartBtn.removeEventListener(MouseEvent.MOUSE_DOWN,this.StartGame);
         this.m_transition = new Trans();
         this.m_transition.alpha = 0;
         addChild(this.m_transition);
         this.m_transition.addEventListener(Event.ENTER_FRAME,this.Transit);
      }
      
      public function Transit(param1:Event) : *
      {
         this.m_transition.alpha += 0.2;
         if(this.m_transition.alpha > 1)
         {
            removeChild(this.m_mainMenu);
            this.StartGame(this.cur_type,this.cur_lev);
            this.m_transition.removeEventListener(Event.ENTER_FRAME,this.Transit);
            removeChild(this.m_transition);
         }
      }
      
      public function StartGame(param1:Number, param2:Number) : *
      {
         var _loc3_:String = null;
         if(this.PlayingMusic != true)
         {
            this.PlayingMusic = true;
            this.MusicChannel.stop();
            if(param1 == 1 || param1 == 2)
            {
               this.MusicChannel = this.AdvSound.play(0,999);
            }
            else
            {
               this.MusicChannel = this.SpeedSound.play(0,999);
            }
         }
         if(param1 == 1)
         {
            _loc3_ = "adventure";
         }
         if(param1 == 2)
         {
            _loc3_ = "puzzle";
         }
         if(param1 == 3)
         {
            _loc3_ = "speed";
         }
         this.m_level = new level(_loc3_,param2,this.lang);
         this.m_level.lng = this.lang;
         trace("COOL");
         this.m_level.name = "m_level";
         addChild(this.m_level);
         this.m_level.scaleX = 0.8;
         this.m_level.scaleY = 0.8;
         this.m_level.x += 16;
         this.m_level.y += 16;
         this.m_timer = new Watch();
         this.m_timer.name = "m_timer";
         addChild(this.m_timer);
         this.m_timer.x = 320;
         this.m_timer.y = 20;
         this.m_timer.startTime = getTimer();
         this.m_timer.addEventListener(Event.ENTER_FRAME,this.TimerUpdate,false,0,true);
         this.m_fps = new FPSCounter();
         this.m_fps.x -= 100;
         this.m_fps.y -= 100;
         addChild(this.m_fps);
         this.m_pauseMenu = new PauseMenu(this.lang);
         addChild(this.m_pauseMenu);
         this.m_pauseMenu.name = "m_pauseMenu";
         this.m_pauseMenu.x = 320;
         this.m_pauseMenu.y = 480;
         this.m_muter = new Muter();
         this.m_muter.x = 620;
         this.m_muter.y = 20;
         addChild(this.m_muter);
         this.m_muter.muteBtn.addEventListener(MouseEvent.CLICK,this.MuteSound);
         this.m_muter.muteLines.visible = !this.Muted;
         stage.addEventListener(KeyboardEvent.KEY_DOWN,this.keyPressed);
         stage.addEventListener(KeyboardEvent.KEY_UP,this.keyReleased);
         stage.focus = this;
      }
      
      public function MuteSound(param1:MouseEvent) : *
      {
         if(this.Muted == false)
         {
            this.Muted = true;
            SoundMixer.soundTransform = new SoundTransform(0);
            this.m_muter.muteLines.visible = false;
         }
         else
         {
            this.Muted = false;
            SoundMixer.soundTransform = new SoundTransform(1);
            this.m_muter.muteLines.visible = true;
         }
      }
      
      public function EndGame() : *
      {
         trace("EndGame");
         this.PlayingMusic = false;
         this.MusicChannel.stop();
         var _loc1_:* = 0;
         while(_loc1_ < this.m_level.windChannels.length)
         {
            this.m_level.windChannels[_loc1_].stop();
            _loc1_++;
         }
         removeChild(this.m_fps);
         this.m_level.removeEventListener(Event.ENTER_FRAME,this.m_level.Update);
         this.m_pauseMenu.removeEventListener(Event.ENTER_FRAME,this.m_pauseMenu.Update);
         this.m_timer.removeEventListener(Event.ENTER_FRAME,this.TimerUpdate);
         removeChild(this.m_level);
         removeChild(this.m_timer);
         removeChild(this.m_pauseMenu);
         removeChild(this.m_muter);
         stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.keyPressed);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.keyReleased);
         this.CreateMainMenu();
      }
      
      public function RetryGame() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.m_level.windChannels.length)
         {
            this.m_level.windChannels[_loc1_].stop();
            _loc1_++;
         }
         removeChild(this.m_fps);
         this.m_level.removeEventListener(Event.ENTER_FRAME,this.m_level.Update);
         this.m_pauseMenu.removeEventListener(Event.ENTER_FRAME,this.m_pauseMenu.Update);
         this.m_timer.removeEventListener(Event.ENTER_FRAME,this.TimerUpdate);
         removeChild(this.m_level);
         removeChild(this.m_timer);
         removeChild(this.m_pauseMenu);
         stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.keyPressed);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.keyReleased);
         this.StartGame(this.cur_type,this.cur_lev);
      }
      
      public function CreateIntroMenu() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         if(this.PlayingMusic != true)
         {
            this.MusicChannel = this.MenuSound.play(0,999);
            this.PlayingMusic = true;
         }
         trace("GOOD");
         this.m_introMenu = new IntroMenu();
         addChild(this.m_introMenu);
         if(this.lang == 1)
         {
            _loc1_ = new Titles();
         }
         else
         {
            _loc1_ = new Titles2();
         }
         _loc1_.x = 320;
         _loc1_.y = 327;
         this.m_introMenu.Buttons = _loc1_;
         this.m_introMenu.addChild(_loc1_);
         if(this.lang == 1)
         {
            _loc2_ = new Names();
         }
         else
         {
            _loc2_ = new Names2();
         }
         _loc2_.x = 332.65;
         _loc2_.y = 100.2;
         this.m_introMenu.GameName = _loc2_;
         this.m_introMenu.addChild(_loc2_);
         this.m_introMenu.Buttons.Starter.addEventListener(MouseEvent.CLICK,this.LoadMenu);
         this.m_introMenu.Buttons.Starter.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         this.m_introMenu.Buttons.Instructer.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         this.m_introMenu.Buttons.Instructer.addEventListener(MouseEvent.CLICK,this.LoadInstructions);
         this.m_introMenu.Buttons.Submiter.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         this.m_introMenu.Buttons.Submiter.addEventListener(MouseEvent.CLICK,this.LoadHiscore);
         this.m_introMenu.Buttons.Morer.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         this.m_introMenu.Buttons.Morer.addEventListener(MouseEvent.CLICK,this.MoreGames);
         this.m_introMenu.Buttons.Crediter.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         this.m_introMenu.Buttons.Crediter.addEventListener(MouseEvent.CLICK,this.LoadCredits);
         this.m_introMenu.ArmorLogo.addEventListener(MouseEvent.CLICK,this.MoreGames);
         this.m_introMenu.ArmorLogo.buttonMode = true;
         this.m_introMenu.ArmorLogo.useHandCursor = true;
      }
      
      public function OverSounder(param1:MouseEvent) : *
      {
         this.OverSound.play(0,1);
      }
      
      public function LoadHiscore(param1:MouseEvent) : *
      {
         var _loc2_:String = "http://ranking.minijuegos.com/APIRankings/apiranking.swf";
         var _loc3_:ApplicationDomain = ApplicationDomain.currentDomain;
         var _loc4_:LoaderContext = new LoaderContext(false,_loc3_);
         Security.allowDomain(_loc2_);
         var _loc5_:URLRequest = new URLRequest(_loc2_);
         var _loc6_:Loader = new Loader();
         _loc6_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.loadComplete);
         _loc6_.load(_loc5_,_loc4_);
         var _loc7_:* = 0;
         this.score = 0;
         var _loc8_:* = 0;
         while(_loc8_ < 32)
         {
            this.score += Math.max(this.The_cookie.data.stats[_loc8_] * 360,0);
            if(this.The_cookie.data.times[_loc8_] != 0)
            {
               this.score += Math.max((this.TimeTable[_loc8_] - this.The_cookie.data.times[_loc8_]) * 12,0);
            }
            trace(this.score);
            _loc8_++;
         }
         _loc7_ = this.score;
         trace(_loc7_);
         if(this.lang == 1)
         {
            this.h = new Hiscore2();
         }
         else
         {
            this.h = new Hiscore();
         }
         this.h.ViewHS.addEventListener(MouseEvent.MOUSE_DOWN,this.ViewHiscores);
         this.h.points_txt.text = _loc7_;
         var _loc9_:* = true;
         _loc8_ = 0;
         while(_loc8_ < 32)
         {
            _loc8_++;
         }
         if(Boolean(_loc9_) && this.The_cookie.data.submited == false)
         {
            this.h.NoHS.visible = false;
            this.h.Reset.visible = false;
            this.hisc = this.h.HS;
            this.hisc.SubmitBTN.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
            this.hisc.SubmitBTN.addEventListener(MouseEvent.CLICK,this.SendHiscore);
         }
         else if(_loc9_)
         {
            this.h.NoHS.visible = false;
            this.h.HS.visible = false;
            this.h.Reset.ResetBtn.addEventListener(MouseEvent.MOUSE_DOWN,this.ClearData);
         }
         else
         {
            this.h.HS.visible = false;
            this.h.Reset.visible = false;
         }
         this.h.BackBTN.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         this.h.BackBTN.addEventListener(MouseEvent.MOUSE_DOWN,this.BackHiscore);
         addChild(this.h);
         this.addChild(_loc6_);
      }
      
      public function InputChanged(param1:Event) : *
      {
         this.hisc.name_txt_2.text = this.hisc.name_txt.text;
         this.hisc.name_txt_2.autoSize = TextFieldAutoSize.LEFT;
         this.hisc.name_txt.autoSize = TextFieldAutoSize.LEFT;
      }
      
      public function ViewHiscores(param1:MouseEvent) : *
      {
         if(this.agi != null)
         {
            this.agi.servicios.verPuntajes();
            this.BackHiscore(new MouseEvent("fdsda"));
         }
      }
      
      public function SendHiscore(param1:MouseEvent) : *
      {
         trace("DFSDKLJFASKLDFJ " + this.agi);
         if(this.agi != null)
         {
            this.agi.servicios.setearPuntaje(this.score);
            this.BackHiscore(new MouseEvent("fdsda"));
            trace("SETEADO");
         }
      }
      
      public function loadComplete(param1:Event) : void
      {
         trace("DADAAAA");
         var _loc2_:String = "e9f8cc2c95410dc34ea939fce5a52dbe";
         this.agi = param1.target.content;
         this.agi.servicios.conectar(_loc2_);
         trace("CNECTED");
      }
      
      internal function closeHandler() : void
      {
         this.The_cookie.data.submited = true;
         removeChild(this.h);
      }
      
      internal function closeHandler2() : void
      {
      }
      
      public function BackHiscore(param1:MouseEvent) : *
      {
         removeChild(this.h);
      }
      
      public function ClearData(param1:MouseEvent) : *
      {
         this.The_cookie.data.submited = false;
         this.The_cookie.data.stats = new Array(32);
         this.The_cookie.data.times = new Array(32);
         this.The_cookie.data.timesString = new Array(32);
         var _loc2_:* = 0;
         while(_loc2_ < 32)
         {
            this.The_cookie.data.stats[_loc2_] = -1;
            this.The_cookie.data.times[_loc2_] = 0;
            this.The_cookie.data.timesString[_loc2_] = "";
            _loc2_++;
         }
         this.The_cookie.data.stats[0] = 0;
         removeChild(this.h);
      }
      
      public function LoadInstructions(param1:MouseEvent) : *
      {
         if(this.lang == 1)
         {
            this.instr = new Instructions();
         }
         else
         {
            this.instr = new Instructions2();
         }
         addChild(this.instr);
         this.instr.OKO.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         this.instr.OKO.addEventListener(MouseEvent.CLICK,this.UnLoadInstructions);
      }
      
      public function UnLoadInstructions(param1:MouseEvent) : *
      {
         removeChild(this.instr);
      }
      
      public function LoadCredits(param1:MouseEvent) : *
      {
         if(this.lang == 1)
         {
            this.crd = new Credits();
         }
         else
         {
            this.crd = new Credits2();
         }
         addChild(this.crd);
         this.crd.OKO.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         this.crd.OKO.addEventListener(MouseEvent.CLICK,this.UnLoadCredits);
      }
      
      public function UnLoadCredits(param1:MouseEvent) : *
      {
         removeChild(this.crd);
      }
      
      public function LoadMenu(param1:MouseEvent) : *
      {
         this.m_transition = new Trans();
         this.m_transition.alpha = 0;
         addChild(this.m_transition);
         this.m_transition.addEventListener(Event.ENTER_FRAME,this.Transit2);
      }
      
      public function Transit2(param1:Event) : *
      {
         this.m_transition.alpha += 0.1;
         if(this.m_transition.alpha > 1)
         {
            removeChild(this.m_introMenu);
            this.CreateMainMenu();
            this.m_transition.removeEventListener(Event.ENTER_FRAME,this.Transit2);
            removeChild(this.m_transition);
         }
      }
      
      public function BackToIntro(param1:MouseEvent) : *
      {
         this.m_transition = new Trans();
         this.m_transition.alpha = 0;
         addChild(this.m_transition);
         this.m_transition.addEventListener(Event.ENTER_FRAME,this.Transit3);
      }
      
      public function Transit3(param1:Event) : *
      {
         this.m_transition.alpha += 0.1;
         if(this.m_transition.alpha > 1)
         {
            removeChild(this.m_mainMenu);
            this.CreateIntroMenu();
            this.m_transition.removeEventListener(Event.ENTER_FRAME,this.Transit3);
            removeChild(this.m_transition);
         }
      }
      
      public function CreateMainMenu() : *
      {
         var _loc1_:* = undefined;
         if(this.PlayingMusic != true)
         {
            this.PlayingMusic = true;
            this.MusicChannel = this.MenuSound.play(0,999);
         }
         this.m_mainMenu = new MainMenu();
         addChild(this.m_mainMenu);
         if(this.lang == 1)
         {
            _loc1_ = new rlb();
         }
         else
         {
            _loc1_ = new rlb2();
         }
         _loc1_.x = 165.9;
         _loc1_.y = 444.6;
         this.m_mainMenu.BackToIntro = _loc1_;
         this.m_mainMenu.addChild(_loc1_);
         this.m_mainMenu.nextpos = new Array(310,452);
         this.m_mainMenu.oldpos = new Array(310,452);
         this.m_mainMenu.flies.vx = 0;
         this.m_mainMenu.flies.vy = 0;
         this.m_mainMenu.flies.addEventListener(Event.ENTER_FRAME,this.FliesMove);
         this.m_mainMenu.BackToIntro.addEventListener(MouseEvent.CLICK,this.BackToIntro);
         this.m_mainMenu.BackToIntro.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         var _loc2_:* = 0;
         while(_loc2_ < 32)
         {
            trace(this.The_cookie.data.stats);
            if(this.The_cookie.data.stats[_loc2_] >= 0)
            {
               this.m_mainMenu["b_" + this.Translation[_loc2_]].addEventListener(MouseEvent.CLICK,this.StartGameBtn);
               this.m_mainMenu["b_" + this.Translation[_loc2_]].addEventListener(MouseEvent.ROLL_OVER,this.Glowin);
               this.m_mainMenu["b_" + this.Translation[_loc2_]].addEventListener(MouseEvent.ROLL_OUT,this.Glowout);
               switch(this.The_cookie.data.stats[_loc2_])
               {
                  case 0:
                     this.m_mainMenu["node_" + (_loc2_ + 1)].gotoAndStop(1);
                     break;
                  case 1:
                     this.m_mainMenu["node_" + (_loc2_ + 1)].gotoAndStop(2);
                     break;
                  case 2:
                     this.m_mainMenu["node_" + (_loc2_ + 1)].gotoAndStop(3);
                     break;
                  case 3:
                     this.m_mainMenu["node_" + (_loc2_ + 1)].gotoAndStop(4);
               }
            }
            else
            {
               this.m_mainMenu["node_" + (_loc2_ + 1)].gotoAndStop(1);
               this.m_mainMenu.Golden_road["Gold_" + (_loc2_ + 1)].visible = false;
               this.m_mainMenu["b_" + this.Translation[_loc2_]].enabled = false;
            }
            this.m_mainMenu["node_" + (_loc2_ + 1)].Glower.visible = false;
            if(this.NewsArray[_loc2_] == true)
            {
               this.m_mainMenu["node_" + (_loc2_ + 1)].Now.visible = true;
            }
            else
            {
               this.m_mainMenu["node_" + (_loc2_ + 1)].Now.visible = false;
            }
            this.m_mainMenu["node_" + (_loc2_ + 1)].Time.text = this.The_cookie.data.timesString[_loc2_];
            this.m_mainMenu["node_" + (_loc2_ + 1)].Time.visible = false;
            _loc2_++;
         }
      }
      
      internal function FliesMove(param1:Event) : *
      {
         this.m_mainMenu.flies.vx += (this.m_mainMenu.nextpos[0] - this.m_mainMenu.flies.x) / 5;
         this.m_mainMenu.flies.vy += (this.m_mainMenu.nextpos[1] - this.m_mainMenu.flies.y) / 5;
         this.m_mainMenu.flies.vx *= 0.7;
         this.m_mainMenu.flies.vy *= 0.7;
         this.m_mainMenu.flies.x += this.m_mainMenu.flies.vx;
         this.m_mainMenu.flies.y += this.m_mainMenu.flies.vy;
      }
      
      internal function Glowin(param1:MouseEvent) : *
      {
         if(this.m_mainMenu.nextpos != [param1.target.x,param1.target.y])
         {
            if(this.NavisChannel != null)
            {
               this.NavisChannel.stop();
            }
            this.NavisChannel = this.NavisSound.play(0,1);
         }
         this.m_mainMenu.nextpos = [param1.target.x,param1.target.y];
         var _loc2_:* = 0;
         while(_loc2_ < 32)
         {
            if("b_" + this.Translation[_loc2_] == param1.target.name)
            {
               this.m_mainMenu["node_" + (_loc2_ + 1)].Glower.visible = true;
               this.m_mainMenu["node_" + (_loc2_ + 1)].Time.visible = true;
            }
            _loc2_++;
         }
      }
      
      internal function Glowout(param1:MouseEvent) : *
      {
         var _loc2_:* = 0;
         while(_loc2_ < 32)
         {
            if("b_" + this.Translation[_loc2_] == param1.target.name)
            {
               this.m_mainMenu["node_" + (_loc2_ + 1)].Time.visible = false;
               this.m_mainMenu["node_" + (_loc2_ + 1)].Glower.visible = false;
            }
            _loc2_++;
         }
      }
      
      public function Recuent() : *
      {
         var Points:*;
         var w:*;
         var i:*;
         var RecuentBoard:* = undefined;
         trace("Recuent");
         RecuentBoard = undefined;
         Points = undefined;
         this.PlayingMusic = false;
         this.MusicChannel.stop();
         this.FinishSound1 = new Finish1();
         this.FinishSound2 = new Finish2();
         if(this.cur_type == 3)
         {
            this.FinishSound2.play(0,1);
         }
         else
         {
            this.FinishSound1.play(0,1);
         }
         w = 0;
         while(w < this.m_level.windChannels.length)
         {
            this.m_level.windChannels[w].stop();
            w++;
         }
         if(this.lang == 1)
         {
            RecuentBoard = new Recuento();
         }
         else
         {
            RecuentBoard = new Recuento2();
         }
         addChild(RecuentBoard);
         RecuentBoard.Rboard.ToMenuBtn.addEventListener(MouseEvent.CLICK,function():*
         {
            EndGame();
            removeChild(RecuentBoard);
         });
         RecuentBoard.Rboard.ToMenuBtn.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         if(this.cur_type == 2)
         {
            RecuentBoard.Rboard.RDcounter.visible = false;
            RecuentBoard.Rboard.BDcounter.visible = false;
            RecuentBoard.Rboard.GDcounter.visible = true;
            RecuentBoard.Rboard.GDcounter.gd.text = this.m_level.myContactListener.GreenCount;
         }
         else
         {
            RecuentBoard.Rboard.RDcounter.visible = true;
            RecuentBoard.Rboard.BDcounter.visible = true;
            RecuentBoard.Rboard.GDcounter.visible = false;
            RecuentBoard.Rboard.BDcounter.bd.text = this.m_level.myContactListener.BlueCount;
            RecuentBoard.Rboard.RDcounter.rd.text = this.m_level.myContactListener.RedCount;
         }
         RecuentBoard.Rboard.Result.A.visible = false;
         RecuentBoard.Rboard.Result.B.visible = false;
         RecuentBoard.Rboard.Result.C.visible = false;
         RecuentBoard.Rboard.Result.F.visible = false;
         RecuentBoard.Rboard.time.text = this.m_timer.mins.text + " : " + this.m_timer.secs.text;
         if(this.cur_type == 2)
         {
            if(this.m_level.myContactListener.GreenCount == 1)
            {
               RecuentBoard.Rboard.Result.A.visible = true;
               if(this.The_cookie.data.stats[this.cur_node - 1] < 3 || this.The_cookie.data.times[this.cur_node - 1] > parseInt(this.m_timer.mins.text) * 60 + parseInt(this.m_timer.secs.text))
               {
                  trace("CAAAAAAAAAAAAAAAAAAAAAAAALAMAR");
                  this.The_cookie.data.times[this.cur_node - 1] = parseInt(this.m_timer.mins.text) * 60 + parseInt(this.m_timer.secs.text);
                  this.The_cookie.data.timesString[this.cur_node - 1] = this.m_timer.mins.text + ":" + this.m_timer.secs.text;
               }
               this.The_cookie.data.stats[this.cur_node - 1] = 3;
            }
            else
            {
               RecuentBoard.Rboard.Result.F.visible = true;
            }
         }
         else
         {
            Points = 0;
            if(parseInt(this.m_timer.mins.text) * 60 + parseInt(this.m_timer.secs.text) <= this.TimeTable[this.cur_node - 1])
            {
               Points += 1;
            }
            if(this.m_level.myContactListener.BlueCount == this.m_level.BDcount && this.m_level.myContactListener.RedCount == this.m_level.RDcount)
            {
               Points += 1;
            }
            if(this.The_cookie.data.stats[this.cur_node - 1] <= 1 + Points)
            {
               if(this.The_cookie.data.stats[this.cur_node - 1] < 1 + Points || this.The_cookie.data.times[this.cur_node - 1] > parseInt(this.m_timer.mins.text) * 60 + parseInt(this.m_timer.secs.text))
               {
                  trace("CAAAAAAAAAAAAAAAAAAAAAAAALAMAR");
                  this.The_cookie.data.times[this.cur_node - 1] = parseInt(this.m_timer.mins.text) * 60 + parseInt(this.m_timer.secs.text);
                  this.The_cookie.data.timesString[this.cur_node - 1] = this.m_timer.mins.text + ":" + this.m_timer.secs.text;
               }
               this.The_cookie.data.stats[this.cur_node - 1] = 1 + Points;
            }
            switch(Points)
            {
               case 0:
                  RecuentBoard.Rboard.Result.C.visible = true;
                  break;
               case 1:
                  RecuentBoard.Rboard.Result.B.visible = true;
                  break;
               case 2:
                  RecuentBoard.Rboard.Result.A.visible = true;
            }
         }
         i = 0;
         while(i < 32)
         {
            if(this.Adjacencies[this.cur_node - 1][i] == 1 && this.The_cookie.data.stats[i] == -1)
            {
               this.NewsArray[i] = true;
               this.The_cookie.data.stats[i] = 0;
            }
            i++;
         }
         trace("WAXXAA" + this.TimeTable[this.cur_node - 1]);
         this.The_cookie.flush();
      }
      
      public function GameOver() : *
      {
         var e:*;
         var r:*;
         var w:*;
         var GameOverBoard:* = undefined;
         trace("GameOver");
         GameOverBoard = undefined;
         e = undefined;
         r = undefined;
         this.PlayingMusic = false;
         this.MusicChannel.stop();
         GameOverBoard = new GameOvero();
         w = 0;
         while(w < this.m_level.windChannels.length)
         {
            this.m_level.windChannels[w].stop();
            w++;
         }
         addChild(GameOverBoard);
         if(this.lang == 1)
         {
            e = new btm();
         }
         else
         {
            e = new btm2();
         }
         e.x = 5.3;
         e.y = 0.75;
         e.scaleX = 1.3;
         e.scaleY = 1.3;
         GameOverBoard.GOboard.addChild(e);
         GameOverBoard.GOboard.ToMenuBtn = e;
         if(this.lang == 1)
         {
            r = new eg();
         }
         else
         {
            r = new eg2();
         }
         r.x = 5;
         r.y = 90.15;
         r.scaleX = 1.3;
         r.scaleY = 1.3;
         GameOverBoard.GOboard.addChild(r);
         GameOverBoard.GOboard.RetryBtn = r;
         GameOverBoard.GOboard.ToMenuBtn.addEventListener(MouseEvent.CLICK,function():*
         {
            EndGame();
            removeChild(GameOverBoard);
         });
         GameOverBoard.GOboard.RetryBtn.addEventListener(MouseEvent.CLICK,function():*
         {
            RetryGame();
            removeChild(GameOverBoard);
         });
         GameOverBoard.GOboard.ToMenuBtn.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
         GameOverBoard.GOboard.RetryBtn.addEventListener(MouseEvent.MOUSE_OVER,this.OverSounder);
      }
      
      internal function TimerUpdate(param1:Event) : *
      {
         if(this.m_level.pause == false)
         {
            this.m_timer.currentTime = getTimer() - this.m_timer.startTime;
         }
         else
         {
            this.m_timer.startTime = getTimer() - this.m_timer.currentTime;
         }
         this.m_timer.m = Math.floor(this.m_timer.currentTime / 60000);
         this.m_timer.s = Math.floor((this.m_timer.currentTime - this.m_timer.m * 60000) / 1000);
         this.m_timer.ms = Math.floor((this.m_timer.currentTime - this.m_timer.m * 60000 - this.m_timer.s * 1000) / 100);
         if(this.m_timer.m <= 9)
         {
            this.m_timer.mins.text = "0" + String(this.m_timer.m);
         }
         else
         {
            this.m_timer.mins.text = String(this.m_timer.m);
         }
         if(this.m_timer.s <= 9)
         {
            this.m_timer.secs.text = "0" + String(this.m_timer.s);
         }
         else
         {
            this.m_timer.secs.text = String(this.m_timer.s);
         }
         this.m_timer.cents.text = String(this.m_timer.ms);
      }
      
      private function keyPressed(param1:KeyboardEvent) : void
      {
         if(param1.keyCode == 80)
         {
            if(this.m_level.ended == false)
            {
               this.m_pauseMenu.Show_Hide(param1 as MouseEvent);
            }
         }
         if(this.m_level.pause == false)
         {
            switch(param1.keyCode)
            {
               case Keyboard.UP:
                  this.m_level.u_pressed = true;
                  break;
               case Keyboard.RIGHT:
                  this.m_level.r_pressed = true;
                  break;
               case Keyboard.LEFT:
                  this.m_level.l_pressed = true;
                  break;
               case 70:
                  this.m_level.l_pressed2 = true;
                  break;
               case 72:
                  this.m_level.r_pressed2 = true;
                  break;
               case 84:
                  this.m_level.u_pressed2 = true;
                  break;
               case 65:
                  this.m_level.l_pressed2 = true;
                  break;
               case 68:
                  this.m_level.r_pressed2 = true;
                  break;
               case 87:
                  this.m_level.u_pressed2 = true;
            }
         }
         else
         {
            this.m_level.u_pressed = false;
            this.m_level.r_pressed = false;
            this.m_level.l_pressed = false;
            this.m_level.l_pressed2 = false;
            this.m_level.r_pressed2 = false;
            this.m_level.u_pressed2 = false;
         }
      }
      
      private function keyReleased(param1:KeyboardEvent) : void
      {
         switch(param1.keyCode)
         {
            case Keyboard.UP:
               this.m_level.u_pressed = false;
               break;
            case Keyboard.RIGHT:
               this.m_level.r_pressed = false;
               break;
            case Keyboard.LEFT:
               this.m_level.l_pressed = false;
               break;
            case 70:
               this.m_level.l_pressed2 = false;
               break;
            case 72:
               this.m_level.r_pressed2 = false;
               break;
            case 84:
               this.m_level.u_pressed2 = false;
               break;
            case 65:
               this.m_level.l_pressed2 = false;
               break;
            case 68:
               this.m_level.r_pressed2 = false;
               break;
            case 87:
               this.m_level.u_pressed2 = false;
         }
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

