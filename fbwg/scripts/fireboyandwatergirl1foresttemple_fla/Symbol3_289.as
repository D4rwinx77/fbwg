package fireboyandwatergirl1foresttemple_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol452")]
   public dynamic class Symbol3_289 extends MovieClip
   {
      
      public var friv_logo:MovieClip;
      
      public var show_friv_logo:*;
      
      public function Symbol3_289()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      internal function frame1() : *
      {
         this.show_friv_logo = true;
         if(this.show_friv_logo)
         {
            this.friv_logo.visible = true;
         }
         else
         {
            this.friv_logo.visible = false;
         }
      }
   }
}

