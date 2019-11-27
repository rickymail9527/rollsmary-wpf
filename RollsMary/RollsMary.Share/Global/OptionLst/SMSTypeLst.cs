using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSTypeLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _telBlst = new List<Option>();

        static SMSTypeLst() {




            _lst.Add(new Option() { Key = SMSTemplateType.SMS_TRANSFER_CENTRE.ToString(), Title = Lang.txtTransferCentre });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOU.ToString(), Title = Lang.global_txtIOU });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOURTN.ToString(), Title = Lang.txtIOURtn });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOU_HOLDCARD.ToString(), Title = Lang.global_txtHoldChipAmt + Lang.global_txtIOU });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOURTN_HOLDCARD.ToString(), Title = Lang.global_txtHoldChipAmt + Lang.txtIOURtn });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOU_OPERATE.ToString(), Title = Lang.txtOperating + Lang.global_txtIOU });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOURTN_OPERATE.ToString(), Title = Lang.txtOperating + Lang.txtIOURtn });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOU_FOREIGN.ToString(), Title = Lang.global_txtForeign + Lang.global_txtIOU });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOURTN_FOREIGN.ToString(), Title = Lang.global_txtForeign + Lang.txtIOURtn });
            //  _lst.Add(new Option() { Key = SMSTemplateType.SMS_TABLEROLL.ToString(), Title = Lang.txtRollWinLoss });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLING_CASH.ToString(), Title = Lang.txtRollingWithCash });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLDAILY.ToString(), Title = Lang.txtRollingDailySettle });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLDAILYSHARE.ToString(), Title = Lang.txtRollingDailySettleShare });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_STORE.ToString(), Title = Lang.type_CS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CHIPI.ToString(), Title = Lang.type_ICS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_M.ToString(), Title = Lang.wMthInterest });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_H.ToString(), Title = Lang.txtFDeSlip });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_S.ToString(), Title = Lang.txtSO });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_C.ToString(), Title = Lang.txtCapitalTranC });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_F.ToString(), Title = Lang.txtCapitalTranF });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_O.ToString(), Title = Lang.txtCapitalTranO });
            //Add(SMSTemplateType.SMS_CAPITAL_Y.ToString(), Lang.txtCapitalTranY);
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_WELCOME.ToString(), Title = Lang.global_txtAgentTypeNew });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_EXP.ToString(), Title = Lang.wExpDesc });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MANUAL.ToString(), Title = Lang.txtSMSManual });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MONTHLYINT.ToString(), Title = Lang.txtMonthlyInt });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOUWARN.ToString(), Title = Lang.txtIOUWarnLst });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_AGENTUPD.ToString(), Title = Lang.txtAgentUpd });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CREDIT.ToString(), Title = Lang.txtUpdMuli });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SUBAGENT_INFO.ToString(), Title = Lang.txtSubAgentInfo });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_ACCOUNTTYPE.ToString(), Title = Lang.txtAccountType });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_EXPDAILY.ToString(), Title = Lang.txtExpDailyRpt });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_DAIROLLRPT.ToString(), Title = Lang.txtRollingDailyRpt });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLING_CASH_RTN.ToString(), Title = Lang.txtRollingCallRtnSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString(), Title = Lang.txtOpenSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), Title = Lang.txtOutSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLTRAN_EXPIRED_HOLD.ToString(), Title = Lang.SMS_ROLLTRAN_EXPIRED_HOLD });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MD_TRIP.ToString(), Title = Lang.txtMD_TripSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP.ToString(), Title = Lang.txtGamblersTripSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE.ToString(), Title = Lang.txtMonthEndSettleSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL.ToString(), Title = Lang.txtMonthEndSettleCanelSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX.ToString(), Title = Lang.txtMonthEndSettleComplexSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX.ToString(), Title = Lang.txtMonthEndSettleCancelComplexSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE_REWARDS.ToString(), Title = Lang.txtMonthEndSettleRewardsSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_REWARDS.ToString(), Title = Lang.txtMonthEndSettleCanelRewardsSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT.ToString(), Title = Lang.txtInstantSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_TO.ToString(), Title = Lang.txtInstantSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL.ToString(), Title = Lang.txtInstantCancelSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL_TO.ToString(), Title = Lang.txtInstantCancelSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_BECOMESHAREHOLDER.ToString(), Title = Lang.txtBecomeHolderSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_BONUSGIFT.ToString(), Title = Lang.txtBonusGiftSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_BONUSPOINTS.ToString(), Title = Lang.global_txtBonusPoint });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_BONUSPOINTS_EXPIRE.ToString(), Title = Lang.txtSMSBounsPointsExpire });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_BFEXPTRAN.ToString(), Title = Lang.txtBfExpTranExpire });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_EXPDAILY_COMPLEX.ToString(), Title = Lang.SMS_EXPDAILY_COMPLEX });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_EXPDAILY_V3.ToString(), Title = Lang.SMS_EXPDAILY_V3 });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_OUTSTORE_LIMIT.ToString(), Title = Lang.SMS_OUTSTORE_LIMIT });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_ONETIME_PW.ToString(), Title = Lang.SMS_ONETIME_PW });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_STORE_NEGATIVE.ToString(), Title = Lang.SMS_STORE_NEGATIVE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_AGENTTYPE.ToString(), Title = Lang.SMS_AGENTTYPE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CREDIT_PRESET.ToString(), Title = Lang.SMS_CREDIT_PRESET });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_DAILY_ACCOUNT.ToString(), Title = Lang.SMS_DAILY_ACCOUNT });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_FIRST_ROLL_FOLLOW.ToString(), Title = Lang.SMS_FIRST_ROLL_FOLLOW });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE.ToString(), Title = Lang.SMS_WELCOME_UPAGENT_NOTICE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_AGENT_FOLLOW_UPD.ToString(), Title = Lang.SMS_AGENT_FOLLOW_UPD });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SHAREROLLING_MACAU.ToString(), Title = Lang.SMS_SHAREROLLING_MACAU });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SHAREROLLING_MANILA.ToString(), Title = Lang.SMS_SHAREROLLING_MANILA });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SHAREROLLING_MIX.ToString(), Title = Lang.SMS_SHAREROLLING_MIX });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SHAREROLLING_COMPANYGROUP.ToString(), Title = Lang.SMS_SHAREROLLING_COMPANYGROUP });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE.ToString(), Title = Lang.SMS_IOUWARN_ONEDAYTOOVERDUE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_SPECIAL_AGENT_CATEGORY.ToString(), Title = Lang.SMS_SPECIAL_AGENT_CATEGORY });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_WELCOME_LVL4TO9.ToString(), Title = Lang.SMS_WELCOME_LVL4TO9 });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF.ToString(), Title = Lang.SMS_INTRODUCE_FOLLOWSTAFF });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_IOU_REJECT.ToString(), Title = Lang.SMS_IOU_REJECT });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CHANGEPWD.ToString(), Title = Lang.SMS_CHANGEPWD });

            //OP#16177 生日訊息
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_BIRTHDAY.ToString(), Title = Lang.SMS_BIRTHDAY });

            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2.ToString(), Title = Lang.txtSMS_TRIP });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_AGENT_SPECIALCREATE.ToString(), Title = Lang.txtIsSpecialCreateAcct });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_AGENT_SPECIALCREATE_REMIND.ToString(), Title = Lang.txtAgentSpecialCreateRemind });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT, Title = Lang.SMS_MDMONITORLST_AGENT_NOTSTANDARDCONTACT });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT, Title = Lang.SMS_MDMONITORLST_PLAYER_NOTSTANDARDCONTACT });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MDMONITORLST_AGENT_DINNERMEETING, Title = Lang.SMS_MDMONITORLST_AGENT_DINNERMEETING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_MDMONITORLST_PLAYER_DINNERMEETING, Title = Lang.SMS_MDMONITORLST_PLAYER_DINNERMEETING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_VIP_BIRTHDAY.ToString(), Title = Lang.SMS_VIP_BIRTHDAY });

            _lst.Add(new Option() { Key = SMSTemplateType.SMS_BIRTHDAY_REMINDER_FOLLOW.ToString(), Title = Lang.SMS_BIRTHDAY_REMINDER_FOLLOW });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_EXPENSE.ToString(), Title = Lang.SMS_EXPENSE });

            _lst.Add(new Option() { Key = SMSTemplateType.SMS_AGENTACCOUNTTYPE_G.ToString(), Title = Lang.txtSMSAgentAccountType_G });

            //SUNERP SMS
            _lst.Add(new Option() { Key = SMSTemplateType.MD_TRIP.ToString(), Title = "SUNERP" + Lang.txtMD_TripSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.PITTRAN_CHECKIN.ToString(), Title = "SUNERP" + Lang.txtOpenSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.PITTRAN_CHECKOUT.ToString(), Title = "SUNERP" + Lang.txtOutSMS });
            _lst.Add(new Option() { Key = SMSTemplateType.PITTRAN_TRIP.ToString(), Title = "SUNERP" + Lang.txtSMS_TRIP });
            _lst.Add(new Option() { Key = SMSTemplateType.TABLEROLL.ToString(), Title = "SUNERP" + Lang.txtRollWinLoss });

            _lst.Add(new Option() { Key = SMSTemplateType.PITTRAN_RELATED_AGENT.ToString(), Title = Lang.SMS_PITTRAN_RELATED_AGENT });
            _lst.Add(new Option() { Key = SMSTemplateType.REMITTANCETRAN.ToString(), Title = Lang.SMS_REMITTANCETRAN });

            _lst.Add(new Option() { Key = SMSTemplateType.SMS_AGENTPROFILECREDITSET.ToString(), Title = Lang.txtSMSAgentProfileCreditSet });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_AGENTPROFILECONDITIONSET_MARKERRETURNDAY.ToString(), Title = Lang.txtSMSAgentProfileConditionSet_MarkerReturnDay });
            _lst.Add(new Option() { Key = SMSTemplateType.POKER_CHECKIN.ToString(), Title = Lang.txtPokerCheckIn });
            _lst.Add(new Option() { Key = SMSTemplateType.POKER_CHECKOUT.ToString(), Title = Lang.txtPokerCheckOut });
            _lst.Add(new Option() { Key = SMSTemplateType.POKERTRAN_CHECKIN.ToString(), Title = Lang.txtPokerCheckIn });
            _lst.Add(new Option() { Key = SMSTemplateType.POKERTRAN_CHECKOUT.ToString(), Title = Lang.txtPokerCheckOut });

            _lst.Add(new Option() { Key = SMSTemplateType.ACCOUNTTYPE_UP.ToString(), Title = Lang.txtAccountTypeUp });
            _lst.Add(new Option() { Key = SMSTemplateType.ACCOUNTTYPE_KEEP.ToString(), Title = Lang.txtAccountTypeKeep });
            _lst.Add(new Option() { Key = SMSTemplateType.ACCOUNTTYPE_REMIND.ToString(), Title = Lang.txtAccountTypeRemind });
            _lst.Add(new Option() { Key = SMSTemplateType.ACCOUNTTYPE_UP_COMP.ToString(), Title = Lang.txtAccountTypeUpComp });
            _lst.Add(new Option() { Key = SMSTemplateType.ROLLINGDAILY_V3.ToString(), Title = Lang.txtSMS_ROLLINGDAILY_V3 });
            _lst.Add(new Option() { Key = SMSTemplateType.IOU_OVER_OUTSTANDING_HALF.ToString(), Title = Lang.SMS_IOU_OVER_OUTSTANDING_HALF });
            _lst.Add(new Option() { Key = SMSTemplateType.CREDIT_CONTROL_CONTACT_RESPONSE.ToString(), Title = Lang.SMS_CREDIT_CONTROL_CONTACT_RESPONSE });
            _lst.Add(new Option() { Key = SMSTemplateType.CREDIT_CONTROL_TEAM_PERFORMANCE_TOTAL.ToString(), Title = Lang.SMS_CREDIT_CONTROL_TEAM_PERFORMANCE_TOTAL });
            _lst.Add(new Option() { Key = SMSTemplateType.CREDIT_CONTROL_NOTICE.ToString(), Title = Lang.SMS_CREDIT_CONTROL_NOTICE });




            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_TRANSFER_CENTRE.ToString(), Title = Lang.txtTransferCentre });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_IOU.ToString(), Title = Lang.global_txtIOU });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_IOURTN.ToString(), Title = Lang.txtIOURtn });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_IOU_HOLDCARD.ToString(), Title = Lang.global_txtHoldChipAmt + Lang.global_txtIOU });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_IOURTN_HOLDCARD.ToString(), Title = Lang.global_txtHoldChipAmt + Lang.txtIOURtn });
            //       _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_TABLEROLL.ToString(), Title = Lang.txtRollWinLoss });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLING_CASH.ToString(), Title = Lang.txtRollingWithCash });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLDAILY.ToString(), Title = Lang.txtRollingDailySettle });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLDAILYSHARE.ToString(), Title = Lang.txtRollingDailySettleShare });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_STORE.ToString(), Title = Lang.type_CS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CHIPI.ToString(), Title = Lang.type_ICS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_M.ToString(), Title = Lang.wMthInterest });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_H.ToString(), Title = Lang.txtFDeSlip });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_S.ToString(), Title = Lang.txtSO });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CAPITAL_F.ToString(), Title = Lang.txtCapitalTranF });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_WELCOME.ToString(), Title = Lang.global_txtAgentTypeNew });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_EXP.ToString(), Title = Lang.wExpDesc });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_MANUAL.ToString(), Title = Lang.txtSMSManual });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_IOUWARN.ToString(), Title = Lang.txtIOUWarnLst });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_AGENTUPD.ToString(), Title = Lang.txtAgentUpd });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CREDIT.ToString(), Title = Lang.txtUpdMuli });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_SUBAGENT_INFO.ToString(), Title = Lang.txtSubAgentInfo });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_DAIROLLRPT.ToString(), Title = Lang.txtRollingDailyRpt });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_ROLLING_CASH_RTN.ToString(), Title = Lang.txtRollingCallRtnSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString(), Title = Lang.txtOpenSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), Title = Lang.txtOutSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL.ToString(), Title = Lang.txtMonthEndSettleCanelSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX.ToString(), Title = Lang.txtMonthEndSettleComplexSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX.ToString(), Title = Lang.txtMonthEndSettleCancelComplexSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT.ToString(), Title = Lang.txtInstantSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_TO.ToString(), Title = Lang.txtInstantSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL.ToString(), Title = Lang.txtInstantCancelSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL_TO.ToString(), Title = Lang.txtInstantCancelSMS });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_BONUSPOINTS_EXPIRE.ToString(), Title = Lang.txtSMSBounsPointsExpire });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_BFEXPTRAN.ToString(), Title = Lang.txtBfExpTranExpire });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_OUTSTORE_LIMIT.ToString(), Title = Lang.SMS_OUTSTORE_LIMIT });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_ONETIME_PW.ToString(), Title = Lang.SMS_ONETIME_PW });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_STORE_NEGATIVE.ToString(), Title = Lang.SMS_STORE_NEGATIVE });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_AGENTTYPE.ToString(), Title = Lang.SMS_AGENTTYPE });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CREDIT_PRESET.ToString(), Title = Lang.SMS_CREDIT_PRESET });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE.ToString(), Title = Lang.SMS_WELCOME_UPAGENT_NOTICE });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_IOUWARN_ONEDAYTOOVERDUE.ToString(), Title = Lang.SMS_IOUWARN_ONEDAYTOOVERDUE });
            _telBlst.Add(new Option() { Key = SMSTemplateType.SMS_CHANGEPWD.ToString(), Title = Lang.SMS_CHANGEPWD });
            _telBlst.Add(new Option() { Key = SMSTemplateType.TABLEROLL.ToString(), Title = Lang.txtRollWinLoss });


        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        public static List<Option> TelBOptions {
            get {
                return _telBlst;
            }
        }
    }
}
