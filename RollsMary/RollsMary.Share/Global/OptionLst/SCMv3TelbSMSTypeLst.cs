using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class SCMv3TelbSMSTypeLst {
        private static List<Option> _lst = new List<Option>();
        static SCMv3TelbSMSTypeLst() {
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_STARTBET.ToString(), Title = Lang.txtSMSSCMv3TelbStartBet });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER.ToString(), Title = Lang.txtSMSSCMv3NewCustomer });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_RESENDPW.ToString(), Title = Lang.txtSMSSCMv3TelbResendPw });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_RESETPW.ToString(), Title = Lang.txtSMSSCMv3TelbResetPw });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_WEBPW.ToString(), Title = Lang.txtSMSSCMv3TelbAgentWebPw });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_CUSTSTORE.ToString(), Title = Lang.txtSMSSCMv3CustStore });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP.ToString(), Title = Lang.txtSMSSCMv3BuyChip });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_EXIT.ToString(), Title = Lang.txtSMSSCMv3TelbExit });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT.ToString(), Title = Lang.txtSMSSCMv3TelbWalletAgentAssignPoint });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT.ToString(), Title = Lang.txtSMSSCMv3TelbWalletCustFundOut });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET.ToString(), Title = Lang.txtTelbWallet });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET.ToString(), Title = Lang.txtSMSSCMv3TelbFundInFromEasyBet });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
