package
{
   import Shared.AS3.BSUIComponent;
   import flash.display.MovieClip;
   
   public dynamic class MeterBarWidget extends BSUIComponent
   {
      
      public static const METERBAR_FILL_COLOR_WHITE:String = "white";
      
      public static const METERBAR_FILL_COLOR_YELLOW:String = "yellow";
      
      public var MeterBarInternal_mc:MovieClip;
      
      private const MAXIMUM_POSSIBLE_LENGTH:Number = 300;
      
      private var _percent:Number = 0;
      
      private var _previousPercent:Number = 0;
      
      private var _barAlpha:Number = 1;
      
      private var m_MaxLength:Number = 300;
      
      public function MeterBarWidget()
      {
         super();
      }
      
      public function get Percent() : Number
      {
         return this._percent;
      }
      
      public function set Percent(param1:Number) : *
      {
         this._previousPercent = this._percent;
         if(this._percent != param1)
         {
            this._percent = param1;
            SetIsDirty();
         }
      }
      
      public function get BarAlpha() : Number
      {
         return this._barAlpha;
      }
      
      public function set BarAlpha(param1:Number) : *
      {
         if(this._barAlpha != param1)
         {
            this._barAlpha = param1;
            SetIsDirty();
         }
      }
      
      public function get maxLength() : Number
      {
         return this.m_MaxLength;
      }
      
      public function set maxLength(param1:Number) : *
      {
         if(this.m_MaxLength != param1 && this.m_MaxLength <= this.MAXIMUM_POSSIBLE_LENGTH)
         {
            this.m_MaxLength = param1;
            SetIsDirty();
         }
      }
      
      public function SetFillBarColor(param1:String) : *
      {
         if(this.MeterBarInternal_mc.Contents.Fill.Container.FillBar)
         {
            this.MeterBarInternal_mc.Contents.Fill.Container.FillBar.gotoAndStop(param1);
         }
      }
      
      override public function onAddedToStage() : void
      {
         super.onAddedToStage();
         this.MeterBarInternal_mc.alpha = this.BarAlpha;
      }
      
      override public function redrawUIComponent() : void
      {
         super.redrawUIComponent();
         this.MeterBarInternal_mc.alpha = this.BarAlpha;
         this.MeterBarInternal_mc.Contents.Fill.gotoAndStop(this.Percent * this.maxLength + 1);
         if(this.MeterBarInternal_mc.Contents.Fill.healthBarLeader != null)
         {
            if(this._previousPercent != this._percent)
            {
               this.MeterBarInternal_mc.Contents.Fill.healthBarLeader.visible = true;
            }
            else
            {
               this.MeterBarInternal_mc.Contents.Fill.healthBarLeader.visible = false;
            }
         }
      }
   }
}

