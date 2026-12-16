package
{
   import fl.transitions.Tween;
   import fl.transitions.TweenEvent;
   import fl.transitions.easing.Bounce;
   import fl.transitions.easing.Strong;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.utils.Timer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol67")]
   public dynamic class AG_Teaser extends MovieClip
   {
      
      public var AGlogo_mc:MovieClip;
      
      public var AGclick_btn:SimpleButton;
      
      public var AGpresented_mc:MovieClip;
      
      public var AGskip_btn:SimpleButton;
      
      public var smash:Smash;
      
      public var timer:Timer;
      
      public var p_in:*;
      
      public function AG_Teaser()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      public function done(param1:Event) : *
      {
         this.timer.stop();
         (this.parent as Game).TeaserOut();
         this.parent.removeChild(this);
      }
      
      public function logo(param1:TweenEvent) : *
      {
         var crunch:Function = null;
         var event:TweenEvent = param1;
         crunch = function(param1:TweenEvent):*
         {
            smash.play();
            AGclick_btn.visible = true;
            new Tween(AGlogo_mc,"y",Bounce.easeOut,60,85,6,false);
            new Tween(AGlogo_mc,"x",Bounce.easeOut,30,50,6,false);
            new Tween(AGpresented_mc,"y",Bounce.easeOut,15,25,6,false);
            new Tween(AGpresented_mc,"x",Bounce.easeOut,110,100,6,false);
         };
         var logo_in:* = new Tween(this.AGlogo_mc,"y",Strong.easeIn,-75,85,12,false);
         logo_in.addEventListener(TweenEvent.MOTION_FINISH,crunch);
      }
      
      public function loadAG(param1:MouseEvent) : void
      {
         var _loc2_:URLRequest = new URLRequest("http://www.addictinggames.com");
         navigateToURL(_loc2_,"_blank");
      }
      
      internal function frame1() : *
      {
         stop();
         this.smash = new Smash();
         this.AGpresented_mc.alpha = 0;
         this.AGclick_btn.visible = false;
         this.AGlogo_mc.y = -70;
         this.timer = new Timer(4000);
         this.timer.addEventListener(TimerEvent.TIMER,this.done);
         this.timer.start();
         this.p_in = new Tween(this.AGpresented_mc,"alpha",Strong.easeIn,0,100,12,false);
         this.p_in.addEventListener(TweenEvent.MOTION_FINISH,this.logo);
         this.AGskip_btn.addEventListener(MouseEvent.CLICK,this.done);
         this.AGclick_btn.addEventListener(MouseEvent.CLICK,this.loadAG);
      }
   }
}

