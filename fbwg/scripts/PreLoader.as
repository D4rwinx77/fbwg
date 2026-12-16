package
{
   import CPMStar.AdLoader;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class PreLoader extends Sprite
   {
      
      internal var loader:Loader;
      
      internal var loaderMC:LoaderMC;
      
      internal var s:*;
      
      internal var LH:*;
      
      public function PreLoader(param1:*)
      {
         var _loc2_:String = null;
         var _loc3_:DisplayObject = null;
         super();
         this.LH = new LoaderHolder();
         addChild(this.LH);
         this.loaderMC = new LoaderMC();
         this.loaderMC.x = 323;
         this.LH.addChild(this.loaderMC);
         this.loaderMC.y = 431;
         this.loaderMC.LoaderBar.scaleX = 0;
         this.tabChildren = false;
         var _loc4_:String = "minijuegosgratis.com";
         var _loc5_:String = param1.loaderInfo.loaderURL;
         var _loc6_:* = _loc5_.lastIndexOf(_loc4_) > 0;
         trace("1.- " + _loc5_ + " -so- " + _loc6_);
         this.addEventListener(Event.ENTER_FRAME,this.loadProgress);
         _loc6_ = true;
         if(_loc6_ == false)
         {
            _loc2_ = "1133Q475133EF";
            _loc3_ = new AdLoader(_loc2_);
            this.LH.adBox.addChild(_loc3_);
         }
         else
         {
            this.LH.adBox.visible = false;
            this.LH.title.y += 150;
         }
      }
      
      public function loadProgress(param1:Event) : *
      {
         var _loc2_:Number = stage.loaderInfo.bytesLoaded / stage.loaderInfo.bytesTotal;
         _loc2_ = Math.round(_loc2_ * 100);
         this.loaderMC.LoaderBar.scaleX = _loc2_ / 100;
         if(stage.loaderInfo.bytesLoaded == stage.loaderInfo.bytesTotal)
         {
            this.loadComplete();
            this.removeEventListener(Event.ENTER_FRAME,this.loadProgress);
         }
      }
      
      public function loadComplete() : *
      {
         this.s = new StartBtn();
         this.s.x = this.loaderMC.x;
         this.s.y = this.loaderMC.y;
         this.s.addEventListener(MouseEvent.MOUSE_DOWN,this.StartDown);
         this.LH.addChild(this.s);
         this.LH.removeChild(this.loaderMC);
      }
      
      public function StartDown(param1:MouseEvent) : *
      {
         stage.frameRate = 25;
         this.removeChild(this.LH);
         (this.parent as Game).CreateTeaser();
      }
   }
}

