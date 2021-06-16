using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Report.Helpers.RptOptionLst {
    class HighDepositLst : OptionLstBase {
        public HighDepositLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll }); //全部
                Options.Add(new Option() { Key = "1000", Title = Lang.txtHighDeposit1000 });  //大額1000
                Options.Add(new Option() { Key = "3000", Title = Lang.txtHighDeposit3000 });    //大額3000
                Options.Add(new Option() { Key = "5000", Title = Lang.txtHighDeposit5000 });    //大額5000
            }
        }
    }
}
