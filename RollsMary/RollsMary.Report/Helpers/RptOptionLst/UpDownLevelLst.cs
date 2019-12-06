using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Report.Helpers.RptOptionLst {
    class UpDownLevelLst : OptionLstBase {
        public UpDownLevelLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll }); //全部
                Options.Add(new Option() { Key = "Up", Title = Lang.txtUpLevel });  //將升級
                Options.Add(new Option() { Key = "Down", Title = Lang.txtDownLevel });    //將降級
            }
        }
    }
}
