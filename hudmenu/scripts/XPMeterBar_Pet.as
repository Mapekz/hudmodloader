package
{
   [Embed(source="/_assets/assets.swf", symbol="symbol845")]
   public dynamic class XPMeterBar_Pet extends MeterBarWidget
   {
      
      public function XPMeterBar_Pet()
      {
         super();
         addFrameScript(0,this.frame1,15,this.frame16);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame16() : *
      {
         gotoAndPlay("Flashing");
      }
   }
}

