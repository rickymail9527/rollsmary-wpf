using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class MTBSMSTypeLst {
        private static List<Option> _lst = new List<Option>();
        static MTBSMSTypeLst() {
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_STARTBET.ToString(), Title = Lang.txtSMSSCMv3TelbStartBet });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER.ToString(), Title = Lang.txtSMSSCMv3NewCustomer });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_RESENDPW.ToString(), Title = Lang.txtSMSSCMv3TelbResendPw });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_RESETPW.ToString(), Title = Lang.txtSMSSCMv3TelbResetPw });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_WEBPW.ToString(), Title = Lang.txtSMSSCMv3TelbAgentWebPw });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_RESET_WEBPW.ToString(), Title = Lang.txtSMSSCMv3TelbAgentResetWebPw });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_CUSTSTORE.ToString(), Title = Lang.txtSMSSCMv3CustStore });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP.ToString(), Title = Lang.txtSMSSCMv3BuyChip });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_EXIT.ToString(), Title = Lang.txtSMSSCMv3TelbExit });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT.ToString(), Title = Lang.txtSMSSCMv3TelbWalletAgentAssignPoint });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT.ToString(), Title = Lang.txtSMSSCMv3TelbWalletCustFundOut });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET.ToString(), Title = Lang.txtTelbWallet });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET.ToString(), Title = Lang.txtSMSSCMv3TelbFundInFromEasyBet });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET.ToString(), Title = Lang.txtSMSSCMv3TelbFundOutToEasyBet });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_DAILY_SUM.ToString(), Title = Lang.txtSMSSCMv3TelbAgentDailySum });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY.ToString(), Title = Lang.txtSMSSCMv3EasyBetAgentDaily });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY.ToString(), Title = Lang.txtSMSSCMv3EasyBetSunPeopleDaily });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT.ToString(), Title = Lang.txtSMSSCMv3SunPeopleEasyBetAssignPoint });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT.ToString(), Title = Lang.txtSMSSCMv3SunPeopleEasyBetFundOut });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELEBET_CHANGE_ZONE.ToString(), Title = Lang.txtSMSSCMv3TelebetChangeZone });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_BUYPOINT.ToString(), Title = Lang.txtSMSSCMv3TelebetAgentBuyPoint });
            //_lst.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY.ToString(), Title = Lang.txtSMSSCMv3MoreThanEightMillionDaily });

            //_lst.Add(new Option() { Key = SMSTemplateType.MTB_EASYBET_SUNPEOPLE_DAILY.ToString(), Title = Lang.txtSMSMTBEasyBetSunPeopleDaily });
            //_lst.Add(new Option() { Key = SMSTemplateType.MTB_SUNPEOPLE_EASYBET_ASSIGN_POINT.ToString(), Title = Lang.txtSMSMTBSunPeopleEasyBetAssignPoint });
            //_lst.Add(new Option() { Key = SMSTemplateType.MTB_SUNPEOPLE_EASYBET_FUND_OUT.ToString(), Title = Lang.txtSMSMTBSunPeopleEasyBetFundOut });
            //_lst.Add(new Option() { Key = SMSTemplateType.MTB_TELEBET_CHANGE_ZONE.ToString(), Title = Lang.txtSMSMTBTelebetChangeZone });
            //_lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_AGENT_BUYPOINT.ToString(), Title = Lang.txtSMSMTBTelebetAgentBuyPoint });
            //_lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_BUYCHIP.ToString(), Title = Lang.txtSMSMTBBuyChip });

            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_AGENT_WEBPW.ToString(), Title = Lang.txtSMSMTBTelbAgentWebPw });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_WALLET.ToString(), Title = Lang.txtSMSMTBTelbWallet });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_NEWCUSTOMER.ToString(), Title = Lang.txtSMSMTBNewCustomer });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_RESENDPW.ToString(), Title = Lang.txtSMSMTBTelbResendPw });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_RESETPW.ToString(), Title = Lang.txtSMSMTBTelbResetPw });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_WALLET_AGENT_ASSIGN_POINT.ToString(), Title = Lang.txtSMSMTBTelbWalletAgentAssignPoint });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_WALLET_CUST_FUND_OUT.ToString(), Title = Lang.txtSMSMTBTelbWalletCustFundOut });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_FUND_IN_FROM_EASYBET.ToString(), Title = Lang.txtSMSMTBTelbFundInFromEasyBet });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_FUND_OUT_TO_EASYBET.ToString(), Title = Lang.txtSMSMTBTelbFundOutToEasyBet });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_EXIT.ToString(), Title = Lang.txtSMSMTBTelbExit });

            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_STARTBET.ToString(), Title = Lang.txtSMSMTBTelbStartBet });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_TELB_AGENT_DAILY_SUM.ToString(), Title = Lang.txtSMSMTBTelbAgentDailySum });
            _lst.Add(new Option() { Key = SMSTemplateType.MTB_EASYBET_AGENT_DAILY.ToString(), Title = Lang.txtSMSMTBEasyBetAgentDaily });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
