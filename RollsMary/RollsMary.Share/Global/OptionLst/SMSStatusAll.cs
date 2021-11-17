using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSStatusAll {
        private static List<Option> _lstType = new List<Option>();
        private static List<Option> _lstTypeStatus = new List<Option>();

        static SMSStatusAll() {
            _lstTypeStatus.Add(new Option() { Key = "Q", Title = Lang.global_btnSend });
            _lstTypeStatus.Add(new Option() { Key = "H", Title = Lang.global_btnHold });
            _lstTypeStatus.Add(new Option() { Key = "C", Title = Lang.txtNeedNotSend });
            _lstTypeStatus.Add(new Option() { Key = "R", Title = Lang.txtRequestNotSend });

            _lstType.AddRange(SMSTypeLst.Options);
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_OPEN.ToString(), Title = Lang.txtSMSOperateOpen });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_OPENCONT.ToString(), Title = Lang.txtSMSOperateOpenCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_CLOSE.ToString(), Title = Lang.txtSMSOperateClose });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_CLOSECONT.ToString(), Title = Lang.txtSMSOperateCloseCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_ADDCAPITAL.ToString(), Title = Lang.txtSMSOperateAddCapital });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_SETTLE_CU.ToString(), Title = Lang.txtSMSOperateSettleCu });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_DAILY.ToString(), Title = Lang.typeOPERATETRANSMSLST_Core });

            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_OPEN.ToString(), Title = Lang.txtSMSOperateOpen });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_OPENCONT.ToString(), Title = Lang.txtSMSOperateOpenCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_CLOSE.ToString(), Title = Lang.txtSMSOperateClose });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT.ToString(), Title = Lang.txtSMSOperateCloseCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL.ToString(), Title = Lang.txtSMSOperateAddCapital });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU.ToString(), Title = Lang.txtSMSOperateSettleCu });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_DAILY.ToString(), Title = Lang.typeOPERATETRANSMSLST_Core });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_OPERATE_RM_UPRATIO.ToString(), Title = Lang.txtSMSOperateUpRatio });

            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_OPEN.ToString(), Title = Lang.txtSMSForeignOpen });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_OPENCONT.ToString(), Title = Lang.txtSMSForeignOpenCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_CLOSE.ToString(), Title = Lang.txtSMSForeignClose });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_CLOSECONT.ToString(), Title = Lang.txtSMSForeignCloseCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_ADDCAPITAL.ToString(), Title = Lang.txtSMSForeignAddCapital });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_SETTLE_CU.ToString(), Title = Lang.txtSMSForeignSettleCu });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL.ToString(), Title = Lang.txtSMSForeignOpenContAddCapital });

            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_BPLAY_OPEN.ToString(), Title = Lang.txtSMSBpPlayOpen });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_BPLAY_OPENCONT.ToString(), Title = Lang.txtSMSBpPlayOpenCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_BPLAY_CLOSE.ToString(), Title = Lang.txtSMSBpPlayClose });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_BPLAY_CLOSECONT.ToString(), Title = Lang.txtSMSBpPlayCloseCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_BPLAY_ADDCAPITAL.ToString(), Title = Lang.txtSMSBpPlayAddCapital });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_BPLAY_SETTLE_CU.ToString(), Title = Lang.txtSMSBpPlaySettleCu });

            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_OPEN.ToString(), Title = Lang.txtSMSFbPlayOpen });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_OPENCONT.ToString(), Title = Lang.txtSMSFbPlayOpenCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_CLOSE.ToString(), Title = Lang.txtSMSFbPlayClose });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_CLOSECONT.ToString(), Title = Lang.txtSMSFbPlayCloseCont });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_ADDCAPITAL.ToString(), Title = Lang.txtSMSFbPlayAddCapital });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_FBPLAY_SETTLE_CU.ToString(), Title = Lang.txtSMSFbPlaySettleCu });

            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_MANUAL_OPERATE.ToString(), Title = Lang.txtSMSManual });

            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_NEWCUSTOMER.ToString(), Title = Lang.global_btnNewWinLossTran });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_RESETPW.ToString(), Title = Lang.txtResetPwd });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_RESENDPW.ToString(), Title = Lang.txtResendPwd });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_OTBUYCHIP.ToString(), Title = Lang.txtOneTimeBuyChip });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_BUYCHIP.ToString(), Title = Lang.txtBuyChip });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_EXIT.ToString(), Title = Lang.txtOutSite });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_AGENT_WEBPW.ToString(), Title = Lang.txtSMSTelBAgentLoginPwd });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_STARTBET.ToString(), Title = Lang.txtTelbStartBet });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_RESET_SH_PW.ToString(), Title = Lang.txtResetTelbShadow_PWD });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CUSTSTORE.ToString(), Title = Lang.txtCustChipTranB });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_AGENT_DAILY_SUM.ToString(), Title = Lang.txtTelbAgentDailySum });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_EASYBET_FUNDIN.ToString(), Title = Lang.txtEasyBetFundIn });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_EASYBET_AGENTDAILY.ToString(), Title = Lang.txtEasyBetAgentDaily });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_TELB_AGENT_WALLET.ToString(), Title = Lang.txtTelbAgentWallet });

            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SHAREROLLING_MACAU.ToString(), Title = Lang.SMS_SHAREROLLING_MACAU });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SHAREROLLING_MANILA.ToString(), Title = Lang.SMS_SHAREROLLING_MANILA });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SHAREROLLING_MIX.ToString(), Title = Lang.SMS_SHAREROLLING_MIX });

            //聯盟E城
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_STARTBET.ToString(), Title = Lang.txtSMSSCMv3TelbStartBet });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_NEWCUSTOMER.ToString(), Title = Lang.txtSMSSCMv3NewCustomer });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_RESENDPW.ToString(), Title = Lang.txtSMSSCMv3TelbResendPw });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_RESETPW.ToString(), Title = Lang.txtSMSSCMv3TelbResetPw });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_WEBPW.ToString(), Title = Lang.txtSMSSCMv3TelbAgentWebPw });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_RESET_WEBPW.ToString(), Title = Lang.txtSMSSCMv3TelbAgentResetWebPw });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_CUSTSTORE.ToString(), Title = Lang.txtSMSSCMv3CustStore });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET, Title = Lang.txtTelbWallet });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP.ToString(), Title = Lang.txtSMSSCMv3BuyChip });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_EXIT.ToString(), Title = Lang.txtSMSSCMv3TelbExit });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT.ToString(), Title = Lang.txtSMSSCMv3TelbWalletAgentAssignPoint });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_WALLET_CUST_FUND_OUT.ToString(), Title = Lang.txtSMSSCMv3TelbWalletCustFundOut });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_FUND_IN_FROM_EASYBET.ToString(), Title = Lang.txtSMSSCMv3TelbFundInFromEasyBet });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET.ToString(), Title = Lang.txtSMSSCMv3TelbFundOutToEasyBet });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_DAILY_SUM.ToString(), Title = Lang.txtSMSSCMv3TelbAgentDailySum });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_EASYBET_AGENT_DAILY.ToString(), Title = Lang.txtSMSSCMv3EasyBetAgentDaily });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_EASYBET_SUNPEOPLE_DAILY.ToString(), Title = Lang.txtSMSSCMv3EasyBetSunPeopleDaily });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT.ToString(), Title = Lang.txtSMSSCMv3SunPeopleEasyBetAssignPoint });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_SUNPEOPLE_EASYBET_FUND_OUT.ToString(), Title = Lang.txtSMSSCMv3SunPeopleEasyBetFundOut });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELEBET_CHANGE_ZONE.ToString(), Title = Lang.txtSMSSCMv3TelebetChangeZone });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_TELB_AGENT_BUYPOINT.ToString(), Title = Lang.txtSMSSCMv3TelebetAgentBuyPoint });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_SCMV3_MORE_THAN_EIGHT_MILLION_DAILY.ToString(), Title = Lang.txtSMSSCMv3MoreThanEightMillionDaily });

            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_AGENTPROFILECREDITSET.ToString(), Title = Lang.txtSMSAgentProfileCreditSet });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY.ToString(), Title = Lang.txtSMSAgentProfileConditionSet_MarkerReturnDay });

            //OP#32066，SMS查詢(CRM)顯示交易類型
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING.ToString(), Title = Lang.SMS_CRM_RESTAURANTBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_RESTAURANTBOOKING_CANCEL });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_FERRYBOOKING.ToString(), Title = Lang.SMS_CRM_FERRYBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_FERRYBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_FERRYBOOKING_CANCEL });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING.ToString(), Title = Lang.SMS_CRM_HELIBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_UPDATE.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_UPDATE });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_CHARTER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_UPDATE.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_CHARTER_UPDATE });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_REFUND.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_CHARTER_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELICLIENT.ToString(), Title = Lang.SMS_CRM_HELICLIENT });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELICLIENT_REFUND.ToString(), Title = Lang.SMS_CRM_HELICLIENT_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_CHECKINBOOKING.ToString(), Title = Lang.SMS_CRM_CHECKINBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_CHECKINBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_CHECKINBOOKING_CANCEL });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_SHOWBOOKING.ToString(), Title = Lang.SMS_CRM_SHOWBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_SHOWBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_SHOWBOOKING_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMIND.ToString(), Title = Lang.SMS_CRM_SHOWBOOKING_REMIND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING.ToString(), Title = Lang.SMS_CRM_ADDITIONALEXPENSESBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_COLLECTKEY.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_COLLECTKEY });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HOTELCHANGE.ToString(), Title = Lang.SMS_CRM_HOTELCHANGE });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING_CANCEL });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_UPDATE.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING_UPDATE });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETSTANDBY.ToString(), Title = Lang.SMS_CRM_AIRTICKETSTANDBY });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT.ToString(), Title = Lang.SMS_CRM_AIRTICKETCLIENT });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_REFUND.ToString(), Title = Lang.SMS_CRM_AIRTICKETCLIENT_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_WAIT.ToString(), Title = Lang.SMS_CRM_AIRTICKETCLIENT_WAIT });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING.ToString(), Title = Lang.SMS_CRM_PRIVATEPLANEBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE.ToString(), Title = Lang.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_LEADINGBOOKING.ToString(), Title = Lang.SMS_CRM_LEADINGBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_LEADINGBOOKING_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_VISABOOKING.ToString(), Title = Lang.SMS_CRM_VISABOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_VISABOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_VISABOOKING_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING.ToString(), Title = Lang.SMS_CRM_PICKUPDROPOFFBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER.ToString(), Title = Lang.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_CHECKINBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_CHECKINBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_SHOWBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_FERRYBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_FERRYBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_LEADINGBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING.ToString(), Title = Lang.SMS_CRM_TRAVELPACKAGEBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING.ToString(), Title = Lang.SMS_CRM_TOURGUIDEBOOKING });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_TOURGUIDEBOOKING_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_TOURGUIDEBOOKING_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_INVENTORY_PURCHASE.ToString(), Title = Lang.SMS_CRM_INVENTORY_PURCHASE });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER.ToString(), Title = Lang.SMS_CRM_PURCHASE_REMINDER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN.ToString(), Title = Lang.SMS_CRM_INV_CUSTWINLOSS_OPEN });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_DEPTRESPROOM.ToString(), Title = Lang.SMS_CRM_DEPTRESPROOM });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER.ToString(), Title = Lang.SMS_STORE_CRM_CASHTRANSFER });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER_REFUND.ToString(), Title = Lang.SMS_STORE_CRM_CASHTRANSFER_REFUND });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_DEPTRESPROOM_CL2.ToString(), Title = Lang.SMS_CRM_DEPTRESPROOM_CL2 });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_DEPTRESPROOM_CL3.ToString(), Title = Lang.SMS_CRM_DEPTRESPROOM_CL3 });
            _lstType.Add(new Option() { Key = SMSTemplateType.SMS_CRM_DEPTRESPROOM_CSAHC.ToString(), Title = Lang.SMS_CRM_DEPTRESPROOM_CSAHC });
        }

        public static List<Option> OptionsType {
            get {
                return _lstType;
            }
        }

        public static List<Option> OptionsStatus {
            get {
                return _lstTypeStatus;
            }
        }
    }
}