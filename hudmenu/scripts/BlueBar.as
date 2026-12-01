package
{
   [Embed(source="/_assets/assets.swf", symbol="symbol1878")]
   public dynamic class BlueBar extends MeterBarWidget
   {
      
      public function BlueBar()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

