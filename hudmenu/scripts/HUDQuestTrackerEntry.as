package
{
   import Shared.GlobalFunc;
   import fl.transitions.Tween;
   import fl.transitions.easing.*;
   import flash.display.MovieClip;
   import scaleform.gfx.Extensions;
   import scaleform.gfx.TextFieldEx;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol742")]
   public class HUDQuestTrackerEntry extends MovieClip
   {
      
      public static const TIMER_CRITICAL_THRESHOLD:Number = 60;
      
      public var Marker_mc:MovieClip;
      
      public var Icon_mc:MovieClip;
      
      public var Title_mc:MovieClip;
      
      public var Sizer_mc:MovieClip;
      
      public var Timer_mc:MovieClip;
      
      private var m_Objectives:Vector.<HUDQuestTrackerObjective>;
      
      private var m_Title:String;
      
      private var m_QuestID:uint;
      
      private var m_posTween:Tween;
      
      private var m_IsEvent:Boolean = false;
      
      private var m_SortIndex:int = 0;
      
      private var m_Timer:Number = -1;
      
      private var m_UseCountdownTimer:Boolean = true;
      
      private var m_IsTimerPaused:Boolean = false;
      
      private var m_UseTimer:Boolean = false;
      
      private var m_Displayed:Boolean = false;
      
      private var m_TimerCritical:Boolean = false;
      
      private var m_QuestDisplayType:uint = GlobalFunc.QUEST_DISPLAY_TYPE_NONE;
      
      private var m_QuestTargetStyle:uint = GlobalFunc.QUEST_TARGET_STYLE_DEFAULT;
      
      private var m_IsNew:Boolean = true;
      
      public var m_TimestampLow:uint = 4294967295;
      
      public var m_TimestampHigh:uint = 4294967295;
      
      public function HUDQuestTrackerEntry()
      {
         super();
         addFrameScript(0,this.frame1,15,this.frame16,16,this.frame17,20,this.frame21,25,this.frame26,30,this.frame31,56,this.frame57,71,this.frame72);
         this.Timer_mc.Text_mc.visible = false;
         this.m_Objectives = new Vector.<HUDQuestTrackerObjective>();
         Extensions.enabled = true;
         if(this.Title_mc.textField != null)
         {
            TextFieldEx.setTextAutoSize(this.Title_mc.textField,TextFieldEx.TEXTAUTOSZ_SHRINK);
         }
      }
      
      public function onQuestDataChange(param1:Array) : void
      {
         var _loc2_:uint = 0;
         while(_loc2_ < param1.length)
         {
            if(param1[_loc2_].questID == this.m_QuestID)
            {
               this.timer = param1[_loc2_].timer;
               return;
            }
            _loc2_++;
         }
      }
      
      public function set timerCritical(param1:Boolean) : void
      {
         if(param1 != this.m_TimerCritical)
         {
            this.m_TimerCritical = param1;
            if(this.m_TimerCritical)
            {
               this.Timer_mc.gotoAndPlay("warning");
            }
            else
            {
               this.Timer_mc.gotoAndStop("idle");
            }
         }
      }
      
      public function set useTimer(param1:Boolean) : void
      {
         if(param1 != this.m_UseTimer)
         {
            this.m_UseTimer = param1;
            this.Timer_mc.Text_mc.visible = this.m_UseTimer;
         }
      }
      
      public function get useTimer() : Boolean
      {
         return this.m_UseTimer;
      }
      
      public function get timer() : Number
      {
         return this.m_Timer;
      }
      
      public function set timer(param1:Number) : void
      {
         this.m_Timer = param1;
         if(this.m_Timer >= 0)
         {
            this.useTimer = true;
            this.Timer_mc.Text_mc.Text_tf.text = "TIME REMAINING - " + GlobalFunc.FormatTimeString(this.m_Timer);
            this.timerCritical = this.m_Timer < TIMER_CRITICAL_THRESHOLD;
            this.UpdateTitleText();
         }
         else
         {
            this.useTimer = false;
            this.timerCritical = false;
         }
      }
      
      public function get useCountdownTimer() : Boolean
      {
         return this.m_UseCountdownTimer;
      }
      
      public function set useCountdownTimer(param1:Boolean) : void
      {
         this.m_UseCountdownTimer = param1;
      }
      
      public function get isTimerPaused() : Boolean
      {
         return this.m_IsTimerPaused;
      }
      
      public function set isTimerPaused(param1:Boolean) : void
      {
         this.m_IsTimerPaused = param1;
      }
      
      public function get fullHeight() : Number
      {
         var _loc1_:Number = Number(this.Sizer_mc.height);
         var _loc2_:uint = 0;
         while(_loc2_ < this.m_Objectives.length)
         {
            _loc1_ += this.m_Objectives[_loc2_].Sizer_mc.height;
            if(this.m_Objectives[_loc2_].Meter_mc.visible)
            {
               _loc1_ += this.m_Objectives[_loc2_].Meter_mc.Internal_mc.Sizer_mc.height;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function set sortIndex(param1:int) : void
      {
         this.m_SortIndex = param1;
      }
      
      public function get sortIndex() : int
      {
         return this.m_SortIndex;
      }
      
      public function get questDisplayType() : uint
      {
         return this.m_QuestDisplayType;
      }
      
      public function set questDisplayType(param1:uint) : void
      {
         this.m_QuestDisplayType = param1;
         this.updateQuestIconState();
      }
      
      public function get QquestTargetStyle() : uint
      {
         return this.m_QuestTargetStyle;
      }
      
      public function set questTargetStyle(param1:uint) : void
      {
         this.m_QuestTargetStyle = param1;
         this.updateQuestIconState();
      }
      
      public function updateQuestIconState() : void
      {
         GlobalFunc.SetQuestKeyframe(this.Icon_mc,this.m_QuestDisplayType,this.m_QuestTargetStyle);
      }
      
      public function set isEvent(param1:Boolean) : void
      {
         this.m_IsEvent = param1;
      }
      
      public function get isEvent() : Boolean
      {
         return this.m_IsEvent;
      }
      
      public function stateUpdate(param1:Boolean = false) : void
      {
         gotoAndPlay("Idle");
         this.m_Displayed = true;
      }
      
      public function get objectives() : Vector.<HUDQuestTrackerObjective>
      {
         return this.m_Objectives;
      }
      
      public function set questID(param1:uint) : void
      {
         this.m_QuestID = param1;
      }
      
      public function get questID() : uint
      {
         return this.m_QuestID;
      }
      
      public function set title(param1:String) : void
      {
         this.m_Title = param1;
         this.UpdateTitleText();
      }
      
      public function UpdateTitleText() : void
      {
         if(this.useTimer)
         {
            this.Title_mc.textField.text = this.m_Title.toUpperCase() + " [" + GlobalFunc.FormatTimeString(this.m_Timer) + "]";
         }
         else
         {
            this.Title_mc.textField.text = this.m_Title.toUpperCase();
         }
      }
      
      public function get title() : String
      {
         return this.m_Title;
      }
      
      public function get isNew() : Boolean
      {
         return this.m_IsNew;
      }
      
      public function set isNew(param1:Boolean) : void
      {
         this.m_IsNew = param1;
      }
      
      private function clearTween() : void
      {
         if(this.m_posTween != null)
         {
            this.m_posTween.stop();
            this.m_posTween = null;
         }
      }
      
      public function fadeIn() : void
      {
         gotoAndPlay("FadeIn");
         this.m_Displayed = true;
      }
      
      public function fadeOut(param1:Boolean = false) : void
      {
         gotoAndPlay(param1 ? "FadeOutFast" : "FadeOut");
      }
      
      public function addObjective(param1:HUDQuestTrackerObjective) : void
      {
         addChild(param1);
         param1.questID = this.m_QuestID;
         this.m_Objectives.push(param1);
      }
      
      public function deleteObjective(param1:HUDQuestTrackerObjective) : void
      {
         this.objectives.splice(this.objectives.indexOf(param1),1);
         this.removeChild(param1);
      }
      
      public function getObjectiveIndexById(param1:uint) : uint
      {
         var _loc3_:uint = 0;
         var _loc2_:uint = uint(uint.MAX_VALUE);
         while(_loc3_ < this.objectives.length)
         {
            if(this.objectives[_loc3_].objectiveID == param1)
            {
               _loc2_ = _loc3_;
               break;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function setYPos(param1:Number, param2:Boolean = false) : void
      {
         this.clearTween();
         if(param2 && this.m_Displayed)
         {
            this.m_posTween = new Tween(this,"y",Regular.easeInOut,this.y,param1,NewQuestTracker.EVENT_DURATION_REARRANGE / 1000,true);
         }
         else
         {
            this.y = param1;
         }
      }
      
      public function arrangeObjectives(param1:Boolean = false) : void
      {
         var aAnimate:Boolean = param1;
         this.m_Objectives.sort(function(param1:HUDQuestTrackerObjective, param2:HUDQuestTrackerObjective):*
         {
            return Number(param1.objectiveID) - Number(param2.objectiveID);
         });
         this.arrangeObjectivesNoSort(aAnimate);
      }
      
      public function newArrangeObjectives(param1:Boolean = false) : void
      {
         var aAnimate:Boolean = param1;
         this.m_Objectives.sort(function(param1:HUDQuestTrackerObjective, param2:HUDQuestTrackerObjective):*
         {
            var _loc3_:int = 0;
            if(param1.displayIndex < param2.displayIndex)
            {
               _loc3_ = -1;
            }
            else if(param2.displayIndex < param1.displayIndex)
            {
               _loc3_ = 1;
            }
            return _loc3_;
         });
         this.arrangeObjectivesNoSort(aAnimate);
      }
      
      public function arrangeObjectivesNoSort(param1:Boolean = false) : void
      {
         var _loc3_:HUDQuestTrackerObjective = null;
         var _loc2_:Number = Number(this.Sizer_mc.height);
         var _loc4_:int = 0;
         while(_loc4_ < this.m_Objectives.length)
         {
            _loc3_ = this.m_Objectives[_loc4_];
            _loc3_.setYPos(_loc2_,param1);
            _loc2_ += _loc3_.Sizer_mc.height;
            if(_loc3_.Meter_mc.visible)
            {
               _loc2_ += _loc3_.Meter_mc.Internal_mc.Sizer_mc.height;
            }
            _loc4_++;
         }
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame16() : *
      {
         stop();
      }
      
      internal function frame17() : *
      {
         stop();
      }
      
      internal function frame21() : *
      {
         stop();
      }
      
      internal function frame26() : *
      {
         stop();
      }
      
      internal function frame31() : *
      {
         stop();
      }
      
      internal function frame57() : *
      {
         stop();
      }
      
      internal function frame72() : *
      {
         stop();
      }
   }
}

