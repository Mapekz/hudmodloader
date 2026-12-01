package
{
   import Shared.AS3.BSUIComponent;
   import Shared.AS3.Data.BSUIDataManager;
   import Shared.AS3.Data.FromClientDataEvent;
   import Shared.AS3.Data.UIDataFromClient;
   import Shared.AS3.Events.CustomEvent;
   import Shared.GlobalFunc;
   import flash.events.Event;
   import flash.utils.getTimer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol815")]
   public dynamic class Messages extends BSUIComponent
   {
      
      public static const EVENT_MESSAGE_VISIBILITY_UPDATE:String = "HUD::MessageVisibilityUpdate";
      
      private static var MAX_SHOWN:uint = 4;
      
      private static var THROTTLE_DURATION:uint = 5 * 1000;
      
      public var MessageArray:Vector.<HUDMessageItemData>;
      
      public var ShownMessageArray:Vector.<HUDMessageItemBase>;
      
      private var MessageSpacing:int = -2;
      
      private var bAnimating:Boolean;
      
      private var ySpacing:Number;
      
      private var bqueuedMessage:Boolean = false;
      
      private var fadingOutMessage:Boolean = false;
      
      private var lastTime:Number = 0;
      
      private var bPauseUpdates:Boolean = false;
      
      private var m_TotalHeight:Number = 0;
      
      private var m_PressAndHoldActive:Boolean = false;
      
      private var m_CurrentPressAndHoldMessage:HUDMessageItemRecentActivity = null;
      
      private var _maxClipHeight:Number = 155;
      
      private var MessagePayload:UIDataFromClient = null;
      
      private var NotificationPayload:UIDataFromClient = null;
      
      private var ThrottledMessages:Vector.<Object>;
      
      private var m_ShowBottomRight:Boolean = false;
      
      public function Messages()
      {
         var processEvent:Function;
         super();
         processEvent = function(param1:Object, param2:Function):*
         {
            var _loc6_:* = undefined;
            var _loc3_:* = param1.events;
            var _loc4_:* = _loc3_.length;
            var _loc5_:* = 0;
            while(_loc5_ < _loc4_)
            {
               _loc6_ = _loc3_[_loc5_];
               param2(_loc6_);
               _loc5_++;
            }
         };
         this.MessageArray = new Vector.<HUDMessageItemData>();
         this.ShownMessageArray = new Vector.<HUDMessageItemBase>();
         this.ThrottledMessages = new Vector.<Object>();
         this.bAnimating = false;
         this.alpha = 1;
         this.MessagePayload = BSUIDataManager.GetDataFromClient("HUDMessageProvider");
         BSUIDataManager.Subscribe("MessageEvents",function(param1:FromClientDataEvent):*
         {
            var arEvent:FromClientDataEvent = param1;
            var messages:* = MessagePayload.data.messages;
            processEvent(arEvent.data,function(param1:Object):*
            {
               var _loc3_:* = undefined;
               var _loc4_:* = undefined;
               var _loc5_:Boolean = false;
               var _loc6_:* = undefined;
               var _loc7_:* = undefined;
               var _loc2_:* = param1.eventIndex;
               switch(param1.eventType)
               {
                  case "new":
                     _loc3_ = MessagePayload.data.messages[_loc2_];
                     _loc4_ = false;
                     if(_loc3_.canBeThrottled)
                     {
                        _loc7_ = 0;
                        while(_loc7_ < ThrottledMessages.length)
                        {
                           if(ThrottledMessages[_loc7_].msg == _loc3_.messageText && ThrottledMessages[_loc7_].title == _loc3_.titleText && ThrottledMessages[_loc7_].header == _loc3_.headerText)
                           {
                              _loc4_ = true;
                              break;
                           }
                           _loc7_++;
                        }
                        if(!_loc4_)
                        {
                           ThrottledMessages.push({
                              "msg":_loc3_.messageText,
                              "title":_loc3_.titleText,
                              "header":_loc3_.headerText,
                              "throttledTime":THROTTLE_DURATION
                           });
                        }
                     }
                     _loc5_ = false;
                     _loc6_ = 0;
                     while(_loc6_ < MessageArray.length)
                     {
                        if(MessageArray[_loc6_].messageID == _loc3_.messageId && MessageArray[_loc6_].type == _loc3_.type && MessageArray[_loc6_].data == _loc3_)
                        {
                           _loc5_ = true;
                           break;
                        }
                        _loc6_++;
                     }
                     if(!_loc4_ && !_loc5_)
                     {
                        MessageArray.push(new HUDMessageItemData(_loc3_.messageId,_loc3_.type,_loc3_,_loc3_.sound));
                     }
                     else
                     {
                        DiscardMessage(_loc3_.messageId);
                     }
                     break;
                  case "remove":
                     _loc3_ = MessagePayload.data.messages[_loc2_];
                     DiscardMessage(_loc3_.messageId);
                     break;
                  case "clear":
                     RemoveMessages(false);
               }
            });
         });
         this.lastTime = getTimer();
         addEventListener(Event.ENTER_FRAME,this.Update);
      }
      
      public function get maxClipHeight_Inspectable() : Number
      {
         return this._maxClipHeight;
      }
      
      public function set maxClipHeight_Inspectable(param1:Number) : void
      {
         this._maxClipHeight = param1;
      }
      
      public function set showBottomRight(param1:Boolean) : void
      {
         if(this.m_ShowBottomRight != param1)
         {
            this.m_ShowBottomRight = param1;
            this.RedrawElements();
         }
      }
      
      private function get pauseUpdates() : Boolean
      {
         return this.bPauseUpdates;
      }
      
      private function set pauseUpdates(param1:Boolean) : void
      {
         var _loc2_:uint = 0;
         if(this.bPauseUpdates != param1)
         {
            this.bPauseUpdates = param1;
            while(_loc2_ < this.ShownMessageArray.length)
            {
               if(this.bPauseUpdates)
               {
                  this.ShownMessageArray[_loc2_].OnPause();
               }
               else
               {
                  this.ShownMessageArray[_loc2_].OnResume();
               }
               _loc2_++;
            }
         }
      }
      
      public function get pressAndHoldActive() : Boolean
      {
         return this.m_PressAndHoldActive;
      }
      
      public function get currentPressAndHoldMessage() : HUDMessageItemRecentActivity
      {
         return this.m_CurrentPressAndHoldMessage;
      }
      
      public function ClearPressAndHoldMessage() : void
      {
         this.m_CurrentPressAndHoldMessage = null;
      }
      
      public function set TutorialShowing(param1:Boolean) : *
      {
         if(this.pauseUpdates && !param1)
         {
            this.lastTime = getTimer();
         }
         this.pauseUpdates = param1;
         this.visible = !param1;
      }
      
      public function get ShownCount() : int
      {
         return this.ShownMessageArray.length;
      }
      
      private function RedrawElements() : void
      {
         var _loc1_:Number = 0;
         var _loc2_:* = this.ShownCount - 1;
         while(_loc2_ >= 0)
         {
            if(this.ShownMessageArray[_loc2_].data.type != "")
            {
               this.ShownMessageArray[_loc2_].redrawDisplayObject();
            }
            else
            {
               this.ShownMessageArray[_loc2_].y = _loc1_;
               if(this.m_ShowBottomRight)
               {
                  _loc1_ -= this.ShownMessageArray[_loc2_].height - this.MessageSpacing;
               }
               else
               {
                  _loc1_ += this.ShownMessageArray[_loc2_].height + this.MessageSpacing;
               }
            }
            _loc2_--;
         }
      }
      
      private function StartMessage(param1:HUDFadingListItem) : void
      {
         param1.FadeIn();
         dispatchEvent(new CustomEvent(EVENT_MESSAGE_VISIBILITY_UPDATE,{
            "messageType":param1.data.type,
            "fadedIn":true
         },true));
         this.m_TotalHeight += param1.height + this.MessageSpacing;
         BSUIDataManager.dispatchEvent(new CustomEvent(GlobalFunc.PLAY_MENU_SOUND,{"soundID":param1.data.sound}));
         if(HUDMessageItemData.IsTeamEvent(param1.data.type))
         {
            this.m_PressAndHoldActive = true;
            BSUIDataManager.dispatchEvent(new CustomEvent(HUDMenu.EVENT_QUICK_HOLD_TOGGLE,{"flyoutHasHold":true}));
            if(this.m_CurrentPressAndHoldMessage == null)
            {
               this.m_CurrentPressAndHoldMessage = param1 as HUDMessageItemRecentActivity;
            }
         }
      }
      
      public function UpdatePositions() : void
      {
         var _loc2_:HUDFadingListItem = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:HUDMessageItemBase = null;
         var _loc6_:uint = 0;
         var _loc7_:HUDMessageItemBase = null;
         var _loc8_:uint = 0;
         var _loc9_:int = 0;
         var _loc10_:Boolean = false;
         var _loc11_:* = undefined;
         var _loc12_:Number = NaN;
         var _loc13_:int = 0;
         var _loc1_:int = this.ShownCount;
         if(_loc1_ == 1)
         {
            _loc2_ = this.ShownMessageArray[0];
            if(!_loc2_.fadeInStarted)
            {
               if(_loc2_.CanFadeIn())
               {
                  this.bAnimating = true;
                  this.StartMessage(_loc2_);
               }
               this.fadingOutMessage = false;
            }
            else if(this.MessageArray.length == 0 && !this.fadingOutMessage && _loc2_.CanFadeOut())
            {
               this.FadeOutMessage(this.ShownMessageArray[0]);
               this.bAnimating = false;
               this.fadingOutMessage = true;
            }
            else
            {
               this.bAnimating = false;
               this.fadingOutMessage = false;
            }
         }
         else if(_loc1_ > 1)
         {
            _loc3_ = 0;
            while(_loc3_ < this.ShownMessageArray.length)
            {
               _loc4_ = 0;
               _loc5_ = this.ShownMessageArray[_loc3_];
               _loc6_ = this.m_ShowBottomRight ? uint(_loc5_.y) : uint(_loc5_.height);
               if(_loc3_ > 0)
               {
                  _loc7_ = this.ShownMessageArray[_loc3_ - 1];
                  _loc8_ = this.m_ShowBottomRight ? uint(_loc7_.height) : uint(_loc7_.y);
                  _loc9_ = this.m_ShowBottomRight ? int(_loc6_ - this.MessageSpacing - _loc8_) : int(_loc6_ + this.MessageSpacing);
                  _loc4_ = this.m_ShowBottomRight ? int(_loc7_.y - _loc9_) : int(_loc9_ - _loc8_);
               }
               this.bAnimating = _loc4_ > 0 || _loc5_.bIsDirty;
               if(!_loc5_.bIsDirty)
               {
                  _loc10_ = !_loc5_.fadeInStarted && _loc5_.CanFadeIn() && this.m_TotalHeight + this.MessageSpacing + _loc5_.height <= this._maxClipHeight;
                  if(_loc10_)
                  {
                     this.StartMessage(_loc5_);
                  }
                  if(this.bAnimating && _loc5_.fadeInStarted)
                  {
                     _loc11_ = 1;
                     _loc12_ = 0;
                     while(_loc12_ < _loc3_)
                     {
                        if(this.ShownMessageArray[_loc12_].fadeInStarted)
                        {
                           if(this.m_ShowBottomRight)
                           {
                              this.ShownMessageArray[_loc12_].y -= _loc11_;
                           }
                           else
                           {
                              this.ShownMessageArray[_loc12_].y += _loc11_;
                           }
                        }
                        _loc12_++;
                     }
                  }
                  else if(!this.fadingOutMessage)
                  {
                     if(!this.bqueuedMessage || _loc1_ == MAX_SHOWN || !_loc10_ && _loc5_.CanFadeIn())
                     {
                        _loc13_ = 0;
                        while(_loc13_ < this.ShownMessageArray.length)
                        {
                           if(this.ShownMessageArray[_loc13_].CanFadeOut())
                           {
                              this.FadeOutMessage(this.ShownMessageArray[_loc13_]);
                              break;
                           }
                           _loc13_++;
                        }
                     }
                  }
               }
               if(!_loc5_.fadeInStarted)
               {
                  return;
               }
               _loc3_++;
            }
         }
      }
      
      private function FadeOutMessage(param1:HUDMessageItemBase) : void
      {
         var _loc2_:* = HUDMessageItemData.GetMessageFadeOutLength(param1.data.type);
         if(_loc2_ != HUDMessageItemData.INVALID_FADE_TIME)
         {
            param1.FadeOutCustomLength(_loc2_);
         }
         else
         {
            param1.FadeOut();
         }
         this.fadingOutMessage = true;
      }
      
      public function RemoveMessages(param1:Boolean) : *
      {
         var _loc3_:Vector.<HUDMessageItemBase> = null;
         var _loc2_:* = int(this.ShownMessageArray.length - 1);
         while(_loc2_ >= 0 && this.ShownMessageArray.length > 0)
         {
            if(!param1 || this.ShownMessageArray[_loc2_].currentFrame >= this.ShownMessageArray[_loc2_].endAnimFrame || this.ShownMessageArray[_loc2_].fullyFadedOut)
            {
               _loc3_ = this.ShownMessageArray.splice(_loc2_,1);
               this.m_TotalHeight -= _loc3_[0].height + this.MessageSpacing;
               this.removeChild(_loc3_[0]);
               this.fadingOutMessage = false;
               BSUIDataManager.dispatchEvent(new CustomEvent(HUDMenu.EVENT_QUICK_HOLD_TOGGLE,{"flyoutHasHold":false}));
               this.m_CurrentPressAndHoldMessage = null;
               this.m_PressAndHoldActive = false;
               dispatchEvent(new CustomEvent(EVENT_MESSAGE_VISIBILITY_UPDATE,{
                  "messageType":_loc3_[0].data.type,
                  "fadedIn":false
               },true));
               this.DiscardMessage(_loc3_[0].data.messageID);
            }
            _loc2_--;
         }
         if(this.ShownMessageArray.length == 0)
         {
            this.m_TotalHeight = 0;
         }
      }
      
      private function DiscardMessage(param1:Number) : *
      {
         BSUIDataManager.dispatchEvent(new CustomEvent("HUDMessages::DiscardMessage",{"id":param1}));
      }
      
      public function Update(param1:Event) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc7_:* = undefined;
         var _loc8_:HUDMessageItemData = null;
         var _loc9_:HUDMessageItemBase = null;
         if(!this.pauseUpdates)
         {
            _loc2_ = getTimer();
            _loc3_ = _loc2_ - this.lastTime;
            _loc4_ = this.ThrottledMessages.length;
            if(_loc4_ > 0)
            {
               _loc7_ = 0;
               while(_loc7_ < _loc4_)
               {
                  this.ThrottledMessages[_loc7_].throttledTime -= _loc3_;
                  _loc7_++;
               }
               while(_loc4_ > 0 && this.ThrottledMessages[0].throttledTime <= 0)
               {
                  this.ThrottledMessages.shift();
                  _loc4_--;
               }
            }
            this.bqueuedMessage = this.MessageArray.length > 0;
            _loc5_ = this.ShownCount > 0;
            this.RemoveMessages(true);
            if(this.bqueuedMessage && !this.bAnimating && !this.fadingOutMessage && this.ShownCount < MAX_SHOWN)
            {
               _loc8_ = this.MessageArray.shift();
               switch(_loc8_.type)
               {
                  case HUDMessageItemData.TYPE_EVENT:
                     _loc9_ = new HUDMessageItemBox();
                     break;
                  case HUDMessageItemData.TYPE_KILL_SINGLE:
                     _loc9_ = new HUDMessageItemKill();
                     break;
                  case HUDMessageItemData.TYPE_KILL_TEAM:
                     _loc9_ = new HUDMessageItemTeamKill();
                     break;
                  case HUDMessageItemData.TYPE_UNDER_ATTACK:
                     _loc9_ = new HUDMessageItemUnderAttack();
                     break;
                  case HUDMessageItemData.TYPE_COMEBACK:
                     _loc9_ = new HUDMessageItemRevenge();
                     break;
                  case HUDMessageItemData.TYPE_KILL_GROUP:
                     _loc9_ = new HUDMessageItemGroupKill();
                     break;
                  case HUDMessageItemData.TYPE_MUTATED_EVENT:
                  case HUDMessageItemData.TYPE_DAILY_OPS:
                  case HUDMessageItemData.TYPE_INFESTATION:
                  case HUDMessageItemData.TYPE_HIDEOUT:
                     _loc9_ = new HUDMessageItemRecentActivity(uiPlatform);
                     break;
                  case HUDMessageItemData.TYPE_CASINO:
                     _loc9_ = new HUDMessageItemCasino();
                     break;
                  default:
                     _loc9_ = new HUDMessageItem();
               }
               _loc9_.data = _loc8_;
               this.addChild(_loc9_);
               this.ShownMessageArray.push(_loc9_ as HUDMessageItemBase);
            }
            this.UpdatePositions();
            _loc6_ = this.ShownCount > 0;
            if(_loc5_ || _loc6_)
            {
               SetIsDirty();
            }
            this.lastTime = _loc2_;
         }
      }
   }
}

