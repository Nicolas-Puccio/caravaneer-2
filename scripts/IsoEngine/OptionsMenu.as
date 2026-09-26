package IsoEngine
{
   import Data.*;
   import Interface.*;
   import flash.display.Sprite;
   
   public class OptionsMenu extends Sprite
   {
      
      public var D:*;
      
      public var BG:*;
      
      public var GD:*;
      
      public var loadSaveDialogue:*;
      
      public var confirmExitDialogue:*;
      
      public var confirmCustomTownDialogue:*;
      
      public var buttons:*;
      
      public function OptionsMenu(param1:*)
      {
         var i:*;
         var textLines:*;
         var buttonFunctions:*;
         var textObjects:*;
         var title:*;
         var maxWidth:*;
         var _GD:* = param1;
         super();
         GD = _GD;
         BG = new Sprite();
         BG.graphics.beginFill(0,0.5);
         BG.graphics.drawRect(0,0,880,495);
         BG.graphics.endFill();
         addChild(BG);
         textLines = [Texts.fetch(1433).toUpperCase(),Texts.fetch(1434).toUpperCase(),Texts.fetch(1435).toUpperCase(),Texts.fetch(1436).toUpperCase()];
         buttonFunctions = [];
         buttonFunctions[0] = function():*
         {
            loadSaveDialogue.update(true);
            loadSaveDialogue.visible = true;
         };
         buttonFunctions[1] = function():*
         {
            loadSaveDialogue.update(false);
            loadSaveDialogue.visible = true;
         };
         buttonFunctions[2] = function():*
         {
            confirmExitDialogue.onApprove = function():*
            {
               GD.exitGame();
            };
            confirmExitDialogue.onCancel = function():*
            {
               confirmExitDialogue.visible = false;
            };
            confirmExitDialogue.visible = true;
         };
         buttonFunctions[3] = function():*
         {
            GD.mapMode.closeDialogue();
         };
         if(GD.parent.fullScreenAllowed)
         {
            textLines.splice(3,0,Texts.fetch(7031).toUpperCase());
            buttonFunctions.splice(3,0,GD.parent.switchFullScreen);
         }
         else
         {
            //-i don't want to change the index of fullscreen for now cause maybe need to enable it in the future, so just replace it
            textLines.splice(3,0,"start new town");
            buttonFunctions.splice(3,0,addCustomTown);
         }
         textObjects = [];
         buttons = [];
         title = new EngineText(Texts.fetch(28).toUpperCase(),16777215,20,"center",0,10,880,30);
         maxWidth = title.textWidth + 40;
         for(i in textLines)
         {
            textObjects[i] = new EngineText(textLines[i],16777215,15,"left",65,0,500,20);
            if(textObjects[i].textWidth + 85 > maxWidth)
            {
               maxWidth = textObjects[i].textWidth + 85;
            }
            buttons[i] = new Button(1,buttonFunctions[i]);
            buttons[i].x = 20;
            buttons[i].y = 55 + i * 40;
         }
         D = new Dialogue(maxWidth,textObjects.length * 40 + 70);
         D.x = 325 - D.dialogueWidth / 2;
         D.y = 248 - D.dialogueHeight / 2;
         for(i in textObjects)
         {
            textObjects[i].y = 57 + i * 40 + 15 - textObjects[i].textHeight / 2;
            D.addToMask(textObjects[i]);
            D.addChild(buttons[i]);
         }
         addChild(D);
         title.width = D.dialogueWidth;
         D.addToMask(title);
         D.drawHorizontalLine(45,0,D.dialogueWidth);
         loadSaveDialogue = new LoadSaveDialogue(GD,GD.parent);
         addChild(loadSaveDialogue);
         loadSaveDialogue.visible = false;
         confirmExitDialogue = new YesNoDialogue();
         confirmExitDialogue.setText(Texts.fetch(5637,GD.Caravans[0].People[0].gender).toUpperCase());
         confirmExitDialogue.visible = false;
         addChild(confirmExitDialogue);

         confirmCustomTownDialogue = new YesNoDialogue();
         confirmCustomTownDialogue.visible = false;
         confirmExitDialogue.onCancel = function():*
         {
            confirmExitDialogue.visible = false;
         };
         addChild(confirmCustomTownDialogue);
      }

      public function addCustomTown() {//-should move this code to GD?
         var towns : * = [];
         var townPresetIndex : *;
         for(townPresetIndex in Presets.town_presets[0])
         {
            var townPreset = Presets.town_presets[0][townPresetIndex];
            var distance : * = Math.abs(GD.Caravans[0].x - townPreset.x) + Math.abs(GD.Caravans[0].y - townPreset.y);
            var industries : * = townPreset.possibleIndustries ? townPreset.possibleIndustries : [];
            //+-HERE ALSO ADD THE ACTUAL INDUSTRIES
            var industryIndex : *;
            for(industryIndex in townPreset.industries)
            {
               industries.push(townPreset.industries[industryIndex].type);
            }

            towns.push({
               index: townPresetIndex,
               distance: distance,
               name: Texts.fetch(townPreset.name),
               industries: industries
            })
         }
         towns.sort(function(a, b) {
            return a.distance - b.distance
         })
         var possibleIndustries : * = towns[0].industries.concat(towns[1].industries, towns[2].industries, towns[3].industries).filter(function(item:*, index:int, arr:Array):Boolean {
            return arr.indexOf(item) == index;
         });
         var closestTownNames : * = towns[0].name + ", " + towns[1].name + ", " + towns[2].name+ ", " + towns[3].name
         confirmExitDialogue.setText("town will have the industries of the following 4 towns\n\n" + closestTownNames)
         //300 250 for industries list scrollableArea


         var slaveCount : * = 0
         var char : *;
         for(char in GD.Caravans[0].People)
         {
            if(GD.Caravans[0].People[char].category == 4)
               slaveCount++;
         }

         var errorText : * = "";
         trace("distance: " + towns[0].distance)
         if(towns[0].distance < 1000)
         {
            trace("too close, canceling");
            errorText += "you are too close to another town.\n";
         }
         if(slaveCount < 5)//+- should remove them from your caravan
         {
            trace("not enough slaves, canceling");
            errorText += "you need 5 slaves.\n";
         }
         if(GD.Caravans[0].money <= 5000000)
         {
            trace("not enough money, canceling");
            errorText += "you need 5.000.000 €\n";
         }

         if(errorText !== "") //- should use YesNoDialogue
         {
            GD.QuickDialogue(errorText);//+-------------------------------------------------------------
            return;
         }

         confirmExitDialogue.visible = true;
         confirmExitDialogue.onApprove = function():*
         {
            var index:* = Presets.town_presets[0].length;
            loadSaveDialogue.nameWriter.txt.text = "before town"+index
            loadSaveDialogue.doSave()

            GD.Caravans[0].money -= 5000000;

            GD.parent.setLocation(index, {
               "name":1,
               "x":GD.Caravans[0].x,
               "y":GD.Caravans[0].y,
               "population":0,
               "obligatoryPeople":[],
               "allowsSlaves":false,
               "locations":[{
                  "x":300,
                  "y":160,
                  "category":1,
                  "subCategory":5,
                  "symbol":18,
                  "visible":true,
                  "name":7007
                  },{
                  "x":225,
                  "y":160,
                  "category":1,
                  "subCategory":1,
                  "symbol":1,
                  "visible":true,
                  "name":1267,
                  "margin":1
               }],
               "industries":[],
               "possibleIndustries":possibleIndustries,
               "cantExpandStorage":false,
               "noPeopleToHire":true,
               "storyOnly":false,
               "defaultStorage":0,
               "constantPopulation":false,
               "storagePrice":800,
               "tax":0.2,
               "electricityPrice":2,
               "noticeability":1000
            }, true);
            GD.Towns[index] = new Town(index,GD);
            GD.Towns[index].altName = "town"+index;

            loadSaveDialogue.nameWriter.txt.text = "town"+index
            loadSaveDialogue.doSave()
            loadSaveDialogue.update(false)
            loadSaveDialogue.normalAction()
         };
      }
      
      public function remove() : *
      {
         var _loc1_:* = undefined;
         while(this.numChildren > 0)
         {
            this.removeChildAt(0);
         }
         for(_loc1_ in buttons)
         {
            buttons[_loc1_].remove();
            buttons[_loc1_] = null;
         }
         buttons = null;
         D = null;
         BG = null;
         confirmExitDialogue.remove();
         confirmExitDialogue = null;
         loadSaveDialogue.remove();
         loadSaveDialogue = null;
         confirmCustomTownDialogue.remove();
         confirmCustomTownDialogue = null;
         GD = null;
      }
   }
}

