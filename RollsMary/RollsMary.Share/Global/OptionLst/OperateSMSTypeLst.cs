using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class OperateSMSTypeLst {
        private static List<Option> _lst = new List<Option>();

        static OperateSMSTypeLst() {
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_OPEN.ToString(), Title = Lang.txtSMSOperateOpen });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_OPENCONT.ToString(), Title = Lang.txtSMSOperateOpenCont });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_CLOSE.ToString(), Title = Lang.txtSMSOperateClose });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT.ToString(), Title = Lang.txtSMSOperateCloseCont });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL.ToString(), Title = Lang.txtSMSOperateAddCapital });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU.ToString(), Title = Lang.txtSMSOperateSettleCu });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_UPRATIO.ToString(), Title = Lang.txtSMSOperateUpRatio });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}