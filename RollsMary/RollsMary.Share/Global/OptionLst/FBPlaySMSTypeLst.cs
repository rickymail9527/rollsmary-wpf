using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class FBPlaySMSTypeLst {
        private static List<Option> _lst = new List<Option>();

        static FBPlaySMSTypeLst() {
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_OPEN.ToString(), Title = Lang.txtSMSFbPlayOpen });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_OPENCONT.ToString(), Title = Lang.txtSMSFbPlayOpenCont });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_CLOSE.ToString(), Title = Lang.txtSMSFbPlayClose });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_CLOSECONT.ToString(), Title = Lang.txtSMSFbPlayCloseCont });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_ADDCAPITAL.ToString(), Title = Lang.txtSMSFbPlayAddCapital });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_SETTLE_CU.ToString(), Title = Lang.txtSMSFbPlaySettleCu });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}