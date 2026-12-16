package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol272")]
   public dynamic class MJTeaser extends MovieClip
   {
      
      public function MJTeaser()
      {
         super();
         addFrameScript(99,this.frame100);
      }
      
      internal function frame100() : *
      {
         stop();
         (this.parent as Game).TeaserOut();
      }
   }
}

