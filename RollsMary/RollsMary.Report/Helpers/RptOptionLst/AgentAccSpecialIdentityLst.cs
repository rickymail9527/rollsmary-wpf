using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Report.Helpers.RptOptionLst {
    class AgentAccSpecialIdentityLst : OptionLstBase {
        private static List<Option> __lst = new List<Option>();
        public AgentAccSpecialIdentityLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "", Title = Lang.txtAll }); //全部
                Options.Add(new Option() { Key = "G01", Title = Lang.AgentAccountType_G01 }); //新星
                Options.Add(new Option() { Key = "G02", Title = Lang.AgentAccountType_G02 }); //明星
                Options.Add(new Option() { Key = "G03", Title = Lang.AgentAccountType_G03 }); //明星+
                Options.Add(new Option() { Key = "G04", Title = Lang.AgentAccountType_G04 }); //星級
                Options.Add(new Option() { Key = "G05", Title = Lang.AgentAccountType_G05 }); //星級+
                Options.Add(new Option() { Key = "G06", Title = Lang.AgentAccountType_G06 }); //王者

            }
        }
    }
}
