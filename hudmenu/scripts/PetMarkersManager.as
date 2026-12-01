package
{
   import Shared.AS3.BSDisplayObject;
   import Shared.AS3.Data.BSUIDataManager;
   import Shared.AS3.Data.FromClientDataEvent;
   import Shared.HUDModes;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2025")]
   public class PetMarkersManager extends BSDisplayObject
   {
      
      public var PetNameplates:Vector.<PetNameplate> = new Vector.<PetNameplate>();
      
      public var UnusedPetNameplates:Vector.<PetNameplate> = new Vector.<PetNameplate>();
      
      private var m_HideMarkers:Boolean = false;
      
      private var m_ValidHudModes:Array;
      
      public function PetMarkersManager()
      {
         super();
      }
      
      public function set hideMarkers(param1:Boolean) : void
      {
         this.m_HideMarkers = param1;
      }
      
      override public function onAddedToStage() : void
      {
         super.onAddedToStage();
         this.m_ValidHudModes = new Array(HUDModes.ALL,HUDModes.ACTIVATE_TYPE,HUDModes.SIT_WAIT_MODE,HUDModes.VERTIBIRD_MODE,HUDModes.POWER_ARMOR,HUDModes.IRON_SIGHTS,HUDModes.DEFAULT_SCOPE_MENU,HUDModes.INSIDE_MEMORY,HUDModes.CAMP_PLACEMENT,HUDModes.CROSSHAIR_AND_ACTIVATE_ONLY);
         BSUIDataManager.Subscribe("HUDModeData",this.onHudModeDataChange);
         BSUIDataManager.Subscribe("PetMarkers",this.onPetMarkersUpdate);
      }
      
      private function onHudModeDataChange(param1:FromClientDataEvent) : *
      {
         this.visible = param1.data.showFloatingMarkers == true && this.m_ValidHudModes.indexOf(param1.data.hudMode) != -1;
      }
      
      private function UpdatePet(param1:PetNameplate, param2:Object) : void
      {
         param1.displayName = param2.displayName;
         param1.entityID = param2.entityID;
         param1.isWounded = param2.isWounded;
         param1.petNameplateDisplayType = param2.petNameplateDisplayType;
         param1.healthPercent = param2.healthPercent;
         if(param2.level != null)
         {
            param1.level = param2.level;
         }
      }
      
      private function onPetMarkersUpdate(param1:FromClientDataEvent) : void
      {
         var _loc2_:Array = null;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:* = 0;
         var _loc9_:PetNameplate = null;
         var _loc10_:PetNameplate = null;
         var _loc11_:PetNameplate = null;
         var _loc12_:Boolean = false;
         var _loc13_:int = 0;
         _loc2_ = param1.data.Markers;
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc6_ = _loc2_[_loc4_];
            _loc7_ = int(this.PetNameplates.length);
            _loc8_ = 0;
            while(_loc8_ < _loc7_)
            {
               _loc9_ = this.PetNameplates[_loc8_];
               if(_loc9_.entityID == _loc6_.entityID)
               {
                  if(_loc6_.isMarkerDirty)
                  {
                     this.UpdatePet(_loc9_,_loc6_);
                  }
                  break;
               }
               _loc8_++;
            }
            if(_loc8_ == _loc7_)
            {
               if(this.UnusedPetNameplates.length == 0)
               {
                  _loc10_ = new PetNameplate();
                  addChild(_loc10_);
               }
               else
               {
                  _loc10_ = this.UnusedPetNameplates.shift();
               }
               _loc10_.visible = !this.m_HideMarkers;
               this.UpdatePet(_loc10_,_loc6_);
               this.PetNameplates.push(_loc10_);
            }
            _loc4_++;
         }
         var _loc5_:int = int(this.PetNameplates.length);
         _loc8_ = int(_loc5_ - 1);
         while(_loc8_ >= 0)
         {
            _loc11_ = this.PetNameplates[_loc8_];
            _loc12_ = false;
            _loc13_ = 0;
            while(!_loc12_ && _loc13_ < _loc3_)
            {
               if(_loc2_[_loc13_].entityID == _loc11_.entityID)
               {
                  _loc12_ = true;
                  _loc11_.visible = !this.m_HideMarkers;
               }
               _loc13_++;
            }
            if(!_loc12_)
            {
               this.UnusedPetNameplates.push(this.PetNameplates.splice(_loc8_,1)[0]);
               this.UnusedPetNameplates[this.UnusedPetNameplates.length - 1].visible = false;
            }
            _loc8_--;
         }
      }
   }
}

