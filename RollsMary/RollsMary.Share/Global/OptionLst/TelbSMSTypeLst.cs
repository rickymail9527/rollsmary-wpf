using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbSMSTypeLst {
        private static List<Option> _lst = new List<Option>();

        //static TelbSMSTypeLst() {
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_NEWCUSTOMER.ToString(), Title = Lang.global_btnNewWinLossTran });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_RESETPW.ToString(), Title = Lang.txtResetPwd });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_RESENDPW.ToString(), Title = Lang.txtResendPwd });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_OTBUYCHIP.ToString(), Title = Lang.txtOneTimeBuyChip });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_BUYCHIP.ToString(), Title = Lang.txtBuyChip });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_EXIT.ToString(), Title = Lang.txtOutSite });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_AGENT_WEBPW.ToString(), Title = Lang.txtSMSTelBAgentLoginPwd });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_STARTBET.ToString(), Title = Lang.txtTelbStartBet });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_RESET_SH_PW.ToString(), Title = Lang.txtResetTelbShadow_PWD });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_CUSTSTORE.ToString(), Title = Lang.txtCustChipTranB });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_AGENT_DAILY_SUM.ToString(), Title = Lang.txtTelbAgentDailySum });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_EASYBET_FUNDIN.ToString(), Title = Lang.txtEasyBetFundIn });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_EASYBET_AGENTDAILY.ToString(), Title = Lang.txtEasyBetAgentDaily });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_AGENT_WALLET.ToString(), Title = Lang.txtTelbAgentWallet });
        //    //OP#20113 電投戶口錢包 
        //    //電投戶口錢包(好E投買點)
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_WALLET_AGENT_ASSIGN_POINT.ToString(), Title = Lang.txtTelbWalletAgentAssignPoint });
        //    _lst.Add(new Option() { Key = SMSTemplateType.SMS_TELB_WALLET_CUST_FUND_OUT.ToString(), Title = Lang.txtTelbWalletCustFundOut });
        //}

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}