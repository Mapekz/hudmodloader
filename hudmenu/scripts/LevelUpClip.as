package
{
   import Shared.AS3.Events.CustomEvent;
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol837")]
   public dynamic class LevelUpClip extends MovieClip
   {
      
      public function LevelUpClip()
      {
         super();
      }
      
      public function AnimateText(param1:String) : *
      {
         dispatchEvent(new CustomEvent(HUDMenu.EVENT_LEVELUP_START,{"displayText":param1},true));
      }
      
      public function ShowPetXP() : *
      {
         dispatchEvent(new CustomEvent(HUDMenu.EVENT_SHOW_PET_XP,{},true));
      }
      
      public function HidePetXP() : *
      {
         dispatchEvent(new CustomEvent(HUDMenu.EVENT_HIDE_PET_XP,{},true));
      }
   }
}

