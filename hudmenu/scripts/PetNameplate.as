package
{
   import Shared.AS3.BSUIComponent;
   import Shared.EnumHelper;
   import Shared.GlobalFunc;
   import flash.display.MovieClip;
   import flash.text.TextField;
   import scaleform.gfx.Extensions;
   import scaleform.gfx.TextFieldEx;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol98")]
   public class PetNameplate extends BSUIComponent
   {
      
      public static const DISPLAY_TYPE_HIDDEN:* = EnumHelper.GetEnum(0);
      
      public static const DISPLAY_TYPE_ICON:* = EnumHelper.GetEnum();
      
      public static const DISPLAY_TYPE_PARTIAL:* = EnumHelper.GetEnum();
      
      public static const DISPLAY_TYPE_COMPLETE:* = EnumHelper.GetEnum();
      
      private static const ICON_SPACING:Number = 5;
      
      private static const NAME_LEVEL_SPACING:Number = 10;
      
      private static const NEAR_FAR_TOGGLE_DISTANCE:Number = 25;
      
      private static const PT_NAMEPLATE_OFFSET:Number = 18;
      
      private static const PT_NAMEPLATE_WIDTH_OFFSET:Number = 100;
      
      private static const PT_NAMEPLATE_MIN_WIDTH:Number = 218;
      
      private static const PET_HEALTHBAR_LENGTH:Number = 194;
      
      public var Name_tf:TextField;
      
      public var Level_tf:TextField;
      
      public var FarNameplate_mc:MovieClip;
      
      public var PetNamePlateNameGroup_mc:MovieClip;
      
      public var PTNameplate_mc:MovieClip;
      
      public var Wounded_mc:MovieClip;
      
      public var HealthBar_mc:MovieClip;
      
      private var m_EntityID:uint;
      
      private var m_Name:String;
      
      private var m_Distance:Number;
      
      private var m_Level:uint = 0;
      
      private var m_IsWounded:Boolean = false;
      
      private var m_PetNameplateDisplayType:Number = DISPLAY_TYPE_COMPLETE;
      
      private var m_HealthPercent:Number = 1;
      
      public function PetNameplate()
      {
         super();
         addFrameScript(0,this.frame1);
         Extensions.enabled = true;
         this.m_EntityID = uint.MAX_VALUE;
         this.m_Name = "";
         this.m_Distance = 0;
         if(this.PetNamePlateNameGroup_mc)
         {
            this.Name_tf = this.PetNamePlateNameGroup_mc.Name_tf;
            this.Level_tf = this.PetNamePlateNameGroup_mc.Level_mc.Level_tf;
            this.PTNameplate_mc = this.PetNamePlateNameGroup_mc.PTNameplate_mc;
            this.Wounded_mc = this.PetNamePlateNameGroup_mc.Wounded_mc;
            this.HealthBar_mc = this.PetNamePlateNameGroup_mc.PetHealthBar_mc;
            this.PetNamePlateNameGroup_mc.Level_mc.gotoAndStop("yellow");
            this.HealthBar_mc.HP.maxLength = PET_HEALTHBAR_LENGTH;
            this.HealthBar_mc.HP.SetFillBarColor(MeterBarWidget.METERBAR_FILL_COLOR_YELLOW);
         }
         TextFieldEx.setTextAutoSize(this.Level_tf,TextFieldEx.TEXTAUTOSZ_SHRINK);
      }
      
      public function set entityID(param1:uint) : void
      {
         this.m_EntityID = param1;
      }
      
      public function get entityID() : uint
      {
         return this.m_EntityID;
      }
      
      public function set displayName(param1:String) : void
      {
         this.m_Name = param1;
         SetIsDirty();
      }
      
      public function set distance(param1:Number) : void
      {
         if(param1 != this.m_Distance)
         {
            this.m_Distance = param1;
            SetIsDirty();
         }
      }
      
      public function set level(param1:uint) : void
      {
         if(param1 != this.m_Level)
         {
            this.m_Level = param1;
            SetIsDirty();
         }
      }
      
      public function set isWounded(param1:Boolean) : void
      {
         if(param1 != this.m_IsWounded)
         {
            this.m_IsWounded = param1;
            SetIsDirty();
         }
      }
      
      public function set petNameplateDisplayType(param1:Number) : void
      {
         if(param1 != this.m_PetNameplateDisplayType)
         {
            this.m_PetNameplateDisplayType = param1;
            SetIsDirty();
         }
      }
      
      public function set healthPercent(param1:Number) : void
      {
         if(param1 != this.m_HealthPercent)
         {
            this.m_HealthPercent = param1;
            SetIsDirty();
         }
      }
      
      override public function redrawUIComponent() : void
      {
         var _loc2_:Array = null;
         var _loc1_:uint = GlobalFunc.COLOR_TEXT_HEADER;
         if(this.m_Distance <= NEAR_FAR_TOGGLE_DISTANCE && this.m_PetNameplateDisplayType > DISPLAY_TYPE_ICON)
         {
            this.PetNamePlateNameGroup_mc.visible = true;
            this.FarNameplate_mc.visible = false;
            this.Wounded_mc.visible = this.m_IsWounded;
            if(this.m_PetNameplateDisplayType == DISPLAY_TYPE_PARTIAL)
            {
               this.HealthBar_mc.visible = false;
            }
            else if(this.m_PetNameplateDisplayType == DISPLAY_TYPE_COMPLETE)
            {
               this.HealthBar_mc.visible = true;
               this.HealthBar_mc.HP.Percent = this.m_HealthPercent;
            }
            this.Name_tf.textColor = _loc1_;
            this.Name_tf.text = this.m_Name;
            this.Level_tf.text = this.m_Level.toString();
            _loc2_ = [];
            _loc2_.push(this.PetNamePlateNameGroup_mc.Level_mc);
            _loc2_.push(this.PetNamePlateNameGroup_mc.PetIconSmall_mc);
            _loc2_.push(this.PetNamePlateNameGroup_mc.Name_tf);
            GlobalFunc.arrangeItems(_loc2_,false,GlobalFunc.ALIGN_CENTER,NAME_LEVEL_SPACING);
            this.PTNameplate_mc.x = this.PetNamePlateNameGroup_mc.Level_mc.x - PT_NAMEPLATE_OFFSET;
            if(this.Name_tf.textWidth + PT_NAMEPLATE_WIDTH_OFFSET > PT_NAMEPLATE_MIN_WIDTH)
            {
               this.PTNameplate_mc.PTNameplateBG_mc.width = this.Name_tf.textWidth + PT_NAMEPLATE_WIDTH_OFFSET;
            }
            else
            {
               this.PTNameplate_mc.PTNameplateBG_mc.width = PT_NAMEPLATE_MIN_WIDTH;
            }
         }
         else
         {
            this.PetNamePlateNameGroup_mc.visible = false;
            this.FarNameplate_mc.visible = this.m_PetNameplateDisplayType >= DISPLAY_TYPE_ICON || this.m_IsWounded;
            this.FarNameplate_mc.gotoAndStop(this.m_IsWounded ? "wounded" : "healthy");
         }
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

