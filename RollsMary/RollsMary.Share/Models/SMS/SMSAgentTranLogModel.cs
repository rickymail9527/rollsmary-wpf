using System;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Models.SMS {

    public class SMSAgentTranLogModel {
        public int wOperation { get; set; }

        public string wDataCode { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode_Old { get; set; }



        private string __wAgentCName;
        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }

        public string wUpdBy { get; set; }

        public string wAuthBy { get; set; }

        public string wCompCName { get; set; }

        public string wLineGrp { get; set; }

        public string wIsOtherLineGrp { get; set; }

        public string wLogDesc { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wDataCodeStr {
            get {
                return "戶口";
            }
        }

        public string wOperationStr {
            get {
                return Global.OptionLst.ActionStatusOptLst.Options.Find(m => m.Key == wOperation.ToString()).Title;
            }
        }

        public string wIsOtherLineGrpStr {
            get {
                return wIsOtherLineGrp == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
            }
        }

        public string wLogDescStr {
            get {
                return ConvertTranLog(wLogDesc).Replace(", ", Environment.NewLine);
            }
        }

        private string ConvertTranLog(string value) {
            var _c = new LogDescConverter();
            return _c.Convert(value, null, "", System.Globalization.CultureInfo.CurrentCulture).ToString();
        }
    }
}