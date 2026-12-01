package HUDMenu_fla
{
   import adobe.utils.*;
   import flash.accessibility.*;
   import flash.desktop.*;
   import flash.display.*;
   import flash.errors.*;
   import flash.events.*;
   import flash.external.*;
   import flash.filters.*;
   import flash.geom.*;
   import flash.globalization.*;
   import flash.media.*;
   import flash.net.*;
   import flash.net.drm.*;
   import flash.printing.*;
   import flash.profiler.*;
   import flash.sampler.*;
   import flash.sensors.*;
   import flash.system.*;
   import flash.text.*;
   import flash.text.engine.*;
   import flash.text.ime.*;
   import flash.ui.*;
   import flash.utils.*;
   import flash.xml.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2094")]
   public dynamic class XPMeter_426 extends MovieClip
   {
      
      public var BG:MovieClip;
      
      public var CurrentLevelField:MovieClip;
      
      public var LeveUpTextClip:LevelUpClip;
      
      public var LevelUPBar:XPMeterBar;
      
      public var LevelUpBracket:MovieClip;
      
      public var NumberText:TextField;
      
      public var NumberText_pet:TextField;
      
      public var NumberText_player:TextField;
      
      public var Optional_mc:XPMeterBar;
      
      public var PetBG:MovieClip;
      
      public var PetLevelUPBar:XPMeterBar_Pet;
      
      public var PlusSign:TextField;
      
      public var PlusSign_pet:TextField;
      
      public var xptext:TextField;
      
      public var xptext_pet:TextField;
      
      public var __setPropDict:Dictionary = new Dictionary(true);
      
      public var __lastFrameProp:int = -1;
      
      public function XPMeter_426()
      {
         super();
         this.__setProp_Optional_mc_XPMeter_Optional_mc_0();
         this.__setProp_LevelUPBar_XPMeter_LevelUPBar_0();
         addEventListener(Event.FRAME_CONSTRUCTED,this.__setProp_handler,false,0,true);
      }
      
      internal function __setProp_Optional_mc_XPMeter_Optional_mc_0() : *
      {
         try
         {
            this.Optional_mc["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.Optional_mc.BarAlpha = 0.5;
         this.Optional_mc.bracketCornerLength = 6;
         this.Optional_mc.bracketLineWidth = 1.5;
         this.Optional_mc.bracketPaddingX = 0;
         this.Optional_mc.bracketPaddingY = 0;
         this.Optional_mc.BracketStyle = "horizontal";
         this.Optional_mc.bShowBrackets = false;
         this.Optional_mc.bUseShadedBackground = false;
         this.Optional_mc.Justification = "left";
         this.Optional_mc.Percent = 0;
         this.Optional_mc.ShadedBackgroundMethod = "Shader";
         this.Optional_mc.ShadedBackgroundType = "normal";
         try
         {
            this.Optional_mc["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_LevelUPBar_XPMeter_LevelUPBar_0() : *
      {
         try
         {
            this.LevelUPBar["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.LevelUPBar.BarAlpha = 1;
         this.LevelUPBar.bracketCornerLength = 6;
         this.LevelUPBar.bracketLineWidth = 1.5;
         this.LevelUPBar.bracketPaddingX = 0;
         this.LevelUPBar.bracketPaddingY = 0;
         this.LevelUPBar.BracketStyle = "horizontal";
         this.LevelUPBar.bShowBrackets = false;
         this.LevelUPBar.bUseShadedBackground = false;
         this.LevelUPBar.Justification = "left";
         this.LevelUPBar.Percent = 0;
         this.LevelUPBar.ShadedBackgroundMethod = "Shader";
         this.LevelUPBar.ShadedBackgroundType = "normal";
         try
         {
            this.LevelUPBar["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_PetLevelUPBar_XPMeter_LevelUpBar_pet_0(param1:int) : *
      {
         if(this.PetLevelUPBar != null && param1 >= 1 && param1 <= 7 && (this.__setPropDict[this.PetLevelUPBar] == undefined || !(int(this.__setPropDict[this.PetLevelUPBar]) >= 1 && int(this.__setPropDict[this.PetLevelUPBar]) <= 7)))
         {
            this.__setPropDict[this.PetLevelUPBar] = param1;
            try
            {
               this.PetLevelUPBar["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            }
            this.PetLevelUPBar.BarAlpha = 1;
            this.PetLevelUPBar.bracketCornerLength = 6;
            this.PetLevelUPBar.bracketLineWidth = 1.5;
            this.PetLevelUPBar.bracketPaddingX = -5;
            this.PetLevelUPBar.bracketPaddingY = 0;
            this.PetLevelUPBar.BracketStyle = "horizontal";
            this.PetLevelUPBar.bShowBrackets = false;
            this.PetLevelUPBar.bUseShadedBackground = false;
            this.PetLevelUPBar.Justification = "left";
            this.PetLevelUPBar.Percent = 1;
            this.PetLevelUPBar.ShadedBackgroundMethod = "Shader";
            this.PetLevelUPBar.ShadedBackgroundType = "normal";
            try
            {
               this.PetLevelUPBar["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            }
         }
      }
      
      internal function __setProp_PetLevelUPBar_XPMeter_LevelUpBar_pet_7(param1:int) : *
      {
         if(this.PetLevelUPBar != null && param1 >= 8 && param1 <= 21 && (this.__setPropDict[this.PetLevelUPBar] == undefined || !(int(this.__setPropDict[this.PetLevelUPBar]) >= 8 && int(this.__setPropDict[this.PetLevelUPBar]) <= 21)))
         {
            this.__setPropDict[this.PetLevelUPBar] = param1;
            try
            {
               this.PetLevelUPBar["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            }
            this.PetLevelUPBar.BarAlpha = 1;
            this.PetLevelUPBar.bracketCornerLength = 6;
            this.PetLevelUPBar.bracketLineWidth = 1.5;
            this.PetLevelUPBar.bracketPaddingX = 0;
            this.PetLevelUPBar.bracketPaddingY = 0;
            this.PetLevelUPBar.BracketStyle = "horizontal";
            this.PetLevelUPBar.bShowBrackets = false;
            this.PetLevelUPBar.bUseShadedBackground = false;
            this.PetLevelUPBar.Justification = "left";
            this.PetLevelUPBar.Percent = 1;
            this.PetLevelUPBar.ShadedBackgroundMethod = "Shader";
            this.PetLevelUPBar.ShadedBackgroundType = "normal";
            try
            {
               this.PetLevelUPBar["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            }
         }
      }
      
      internal function __setProp_handler(param1:Object) : *
      {
         var _loc2_:int = int(currentFrame);
         if(this.__lastFrameProp == _loc2_)
         {
            return;
         }
         this.__lastFrameProp = _loc2_;
         this.__setProp_PetLevelUPBar_XPMeter_LevelUpBar_pet_0(_loc2_);
         this.__setProp_PetLevelUPBar_XPMeter_LevelUpBar_pet_7(_loc2_);
      }
   }
}

