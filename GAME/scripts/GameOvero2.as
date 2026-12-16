package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol144")]
   public dynamic class GameOvero2 extends MovieClip
   {
      
      public var GOboard:MovieClip;
      
      public var Tapper:MovieClip;
      
      public var v:*;
      
      public var acc:*;
      
      public function GameOvero2()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      public function Ease(param1:Event) : *
      {
         var _loc2_:* = 235.7;
         if(param1.target.y < _loc2_ - 100)
         {
            this.acc = -(param1.target.y - _loc2_) / 20;
         }
         else
         {
            this.acc = -(param1.target.y - _loc2_) / 10;
         }
         param1.target.y += this.v;
         this.v += this.acc;
         if(param1.target.y < _loc2_ - 100)
         {
            this.v *= 0.8;
         }
         else
         {
            this.v *= 0.6;
         }
         if(Math.abs(_loc2_ - param1.target.y) < 0.2 && Math.abs(this.v) < 0.2)
         {
            param1.target.y = _loc2_;
         }
         this.Tapper.alpha = Math.abs((param1.target.y + 164) / 390);
      }
      
      internal function frame1() : *
      {
         stop();
         this.GOboard.addEventListener(Event.ENTER_FRAME,this.Ease);
         this.v = 0;
         this.acc = 0;
         this.Tapper.alpha = 0;
      }
   }
}

