package
{
   import Shared.AS3.BSUIComponent;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.geom.Point;
   import scaleform.gfx.Extensions;
   import scaleform.gfx.TextFieldEx;
   
   public class EncounterMeter extends BSUIComponent
   {
      
      private static const ICON_OFFSET:* = 16;
      
      private static const TEXT_BUFFER:* = 32;
      
      public var MeterBar_mc:MeterBarWidget;
      
      public var MeterBarNonhostile_mc:MeterBarWidget;
      
      public var MeterFrame_mc:MovieClip;
      
      public var DisplayText_mc:MovieClip;
      
      public var DoTIconsManager_mc:DoTIconsManager;
      
      public var EncounterHolder_mc:EncounterHolder;
      
      public var HuntedTargetIcon_mc:MovieClip;
      
      private var m_EncounterIconType:uint = 0;
      
      private var m_EncounterIconLevel:uint = 0;
      
      private var m_DoTDamage:Boolean = false;
      
      private var m_Hostile:Boolean = true;
      
      private var m_ActiveMeter:MeterBarWidget;
      
      private var m_MaxNameWidth:uint = 0;
      
      private var m_IconPositionDirty:Boolean = false;
      
      public function EncounterMeter()
      {
         super();
         Extensions.enabled = true;
         this.DoTIconsManager_mc.alignment = DoTIconsManager.ALIGNMENT_RIGHT;
         visible = false;
         this.m_ActiveMeter = this.MeterBar_mc;
         this.m_MaxNameWidth = this.MeterFrame_mc.width - this.EncounterHolder_mc.width;
         if(this.DisplayText_mc)
         {
            this.DisplayText_mc.DisplayText_tf.width = this.m_MaxNameWidth;
         }
         if(this.EncounterHolder_mc)
         {
            this.EncounterHolder_mc.visible = false;
         }
      }
      
      public function SetMeterPercent(param1:Number) : *
      {
         if(param1 >= 0)
         {
            this.m_ActiveMeter.Percent = param1;
            visible = true;
         }
         else
         {
            this.m_ActiveMeter.Percent = -1;
            visible = false;
         }
      }
      
      public function SetMeterName(param1:String) : *
      {
         var _loc3_:Point = null;
         var _loc4_:Number = NaN;
         var _loc2_:String = param1.toUpperCase();
         if(Boolean(this.DisplayText_mc) && this.DisplayText_mc.DisplayText_tf.text != _loc2_)
         {
            this.m_IconPositionDirty = true;
            this.DisplayText_mc.gotoAndStop("OneLine");
            this.DisplayText_mc.DisplayText_tf.width = this.m_MaxNameWidth;
            this.DisplayText_mc.DisplayText_tf.text = _loc2_;
            TextFieldEx.setTextAutoSize(this.DisplayText_mc.DisplayText_tf,TextFieldEx.TEXTAUTOSZ_NONE);
            if(this.DisplayText_mc.DisplayText_tf.textWidth > this.m_MaxNameWidth)
            {
               _loc4_ = Math.ceil(this.DisplayText_mc.DisplayText_tf.textWidth / 2) + TEXT_BUFFER;
               this.DisplayText_mc.gotoAndStop("MultiLine");
               if(_loc4_ < this.m_MaxNameWidth)
               {
                  this.DisplayText_mc.DisplayText_tf.width = _loc4_;
               }
               else
               {
                  this.DisplayText_mc.DisplayText_tf.width = this.m_MaxNameWidth;
               }
               TextFieldEx.setTextAutoSize(this.DisplayText_mc.DisplayText_tf,TextFieldEx.TEXTAUTOSZ_SHRINK);
            }
            this.DisplayText_mc.DisplayText_tf.text = _loc2_;
            _loc3_ = this.localToGlobal(new Point(this.MeterFrame_mc.x + this.MeterFrame_mc.width / 2,0));
            this.DisplayText_mc.DisplayText_tf.x = this.DisplayText_mc.globalToLocal(_loc3_).x - this.DisplayText_mc.DisplayText_tf.width / 2;
         }
      }
      
      public function ResetDamageList() : void
      {
         if(this.m_DoTDamage)
         {
            if(Boolean(this.DoTIconsManager_mc) && this.DoTIconsManager_mc.isActive())
            {
               this.DoTIconsManager_mc.reset();
            }
         }
      }
      
      public function SetDamageList(param1:Array) : void
      {
         if(this.DoTIconsManager_mc)
         {
            this.DoTIconsManager_mc.populateIcons(param1);
         }
      }
      
      public function SetEncounter(param1:uint, param2:uint) : void
      {
         if(this.m_EncounterIconType != param1 || this.m_EncounterIconLevel != param2 || this.m_IconPositionDirty)
         {
            this.m_EncounterIconType = param1;
            this.m_EncounterIconLevel = param2;
            if(this.EncounterHolder_mc)
            {
               if(this.m_EncounterIconLevel > 0 && this.m_EncounterIconType > EncounterHolder.ENCOUNTER_TYPE_NONE)
               {
                  this.EncounterHolder_mc.visible = true;
                  this.EncounterHolder_mc.SetIcon(this.m_EncounterIconType,this.m_EncounterIconLevel,false);
                  addEventListener(Event.ENTER_FRAME,this.onSetIconPosition);
               }
               else
               {
                  this.EncounterHolder_mc.visible = false;
               }
            }
         }
      }
      
      private function onSetIconPosition() : *
      {
         var _loc1_:Number = (this.DisplayText_mc.DisplayText_tf.width - this.DisplayText_mc.DisplayText_tf.textWidth) / 2;
         var _loc2_:Point = this.DisplayText_mc.localToGlobal(new Point(this.DisplayText_mc.DisplayText_tf.x + _loc1_,0));
         this.EncounterHolder_mc.x = this.globalToLocal(_loc2_).x - ICON_OFFSET - this.EncounterHolder_mc.width * 0.5;
         removeEventListener(Event.ENTER_FRAME,this.onSetIconPosition);
         this.m_IconPositionDirty = false;
      }
      
      public function SetMeterHostile(param1:Boolean) : *
      {
         if(param1 != this.m_Hostile)
         {
            this.m_Hostile = param1;
            gotoAndStop(param1 ? "Hostile" : "Nonhostile");
            this.m_ActiveMeter = this.m_Hostile ? this.MeterBar_mc : this.MeterBarNonhostile_mc;
         }
      }
   }
}

