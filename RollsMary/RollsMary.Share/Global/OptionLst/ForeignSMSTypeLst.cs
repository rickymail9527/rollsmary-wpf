using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ForeignSMSTypeLst {
        private static List<Option> _lst = new List<Option>();

        static ForeignSMSTypeLst() {
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_OPEN.ToString(), Title = Lang.txtSMSForeignOpen });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_OPENCONT.ToString(), Title = Lang.txtSMSForeignOpenCont });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_CLOSE.ToString(), Title = Lang.txtSMSForeignClose });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_CLOSECONT.ToString(), Title = Lang.txtSMSForeignCloseCont });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_ADDCAPITAL.ToString(), Title = Lang.txtSMSForeignAddCapital });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_SETTLE_CU.ToString(), Title = Lang.txtSMSForeignSettleCu });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL.ToString(), Title = Lang.txtSMSForeignOpenContAddCapital });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}