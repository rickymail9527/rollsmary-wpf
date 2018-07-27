using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSTemplateTypeLst {
        private static List<Option> __lst = new List<Option>();

        static SMSTemplateTypeLst() {
            __lst.Add(new Option() { Key = "SMS_CUSTWINLOSS_OPEN", Title = "開場訊息" });
            __lst.Add(new Option() { Key = "SMS_CUSTWINLOSS_EXIT", Title = "離場訊息" });
            __lst.Add(new Option() { Key = "GLOBAL", Title = "GLOBAL" });
            __lst.Add(new Option() { Key = "SMS_IOU", Title = "SMS_IOU" });
            __lst.Add(new Option() { Key = "SMS_IOURTN", Title = "SMS_IOURTN" });
            __lst.Add(new Option() { Key = "SMS_IOU_OPERATE", Title = "SMS_IOU_OPERATE" });
            __lst.Add(new Option() { Key = "SMS_IOURTN_OPERATE", Title = "SMS_IOURTN_OPERATE" });
            __lst.Add(new Option() { Key = "SMS_IOU_FOREIGN", Title = "SMS_IOU_FOREIGN" });
            __lst.Add(new Option() { Key = "SMS_IOURTN_FOREIGN", Title = "SMS_IOURTN_FOREIGN" });
            __lst.Add(new Option() { Key = "SMS_TABLEROLL", Title = "轉碼及上下數" });
            __lst.Add(new Option() { Key = "SMS_STORE", Title = "SMS_STORE" });
            __lst.Add(new Option() { Key = "SMS_CHIPI", Title = "SMS_CHIPI" });
            __lst.Add(new Option() { Key = "SMS_MANUAL", Title = "SMS_MANUAL" });
            __lst.Add(new Option() { Key = "SMS_ROLLDAILY", Title = "SMS_ROLLDAILY" });
            __lst.Add(new Option() { Key = "SMS_ROLLDAILYSHARE", Title = "SMS_ROLLDAILYSHARE" });
            __lst.Add(new Option() { Key = "SMS_WELCOME", Title = "SMS_WELCOME" });
            __lst.Add(new Option() { Key = "SMS_EXP", Title = "SMS_EXP" });
            __lst.Add(new Option() { Key = "SMS_MONTHLYINT", Title = "SMS_MONTHLYINT" });
            __lst.Add(new Option() { Key = "SMS_IOUWARN", Title = "SMS_IOUWARN" });
            __lst.Add(new Option() { Key = "SMS_CAPITAL", Title = "SMS_CAPITAL" });
            __lst.Add(new Option() { Key = "SMS_CAPITAL_M", Title = "SMS_CAPITAL_M" });
            __lst.Add(new Option() { Key = "SMS_CAPITAL_H", Title = "SMS_CAPITAL_H" });
            __lst.Add(new Option() { Key = "SMS_CAPITAL_F", Title = "SMS_CAPITAL_F" });
            __lst.Add(new Option() { Key = "SMS_CAPITAL_O", Title = "SMS_CAPITAL_O" });
            __lst.Add(new Option() { Key = "SMS_CAPITAL_S", Title = "SMS_CAPITAL_S" });
            __lst.Add(new Option() { Key = "SMS_CAPITAL_C", Title = "SMS_CAPITAL_C" });
            __lst.Add(new Option() { Key = "SMS_CAPITAL_Y", Title = "SMS_CAPITAL_Y" });
            __lst.Add(new Option() { Key = "SMS_AGENTUPD", Title = "SMS_AGENTUPD" });
            __lst.Add(new Option() { Key = "SMS_ELITE_CHECKIN", Title = "SMS_ELITE_CHECKIN" });
            __lst.Add(new Option() { Key = "SMS_CREDIT", Title = "SMS_CREDIT" });
            __lst.Add(new Option() { Key = "SMS_SUBAGENT_INFO", Title = "SMS_SUBAGENT_INFO" });
            __lst.Add(new Option() { Key = "SMS_OPERATE_OPEN", Title = "SMS_OPERATE_OPEN" });
            __lst.Add(new Option() { Key = "SMS_OPERATE_OPENCONT", Title = "SMS_OPERATE_OPENCONT" });
            __lst.Add(new Option() { Key = "SMS_OPERATE_CLOSE", Title = "SMS_OPERATE_CLOSE" });
            __lst.Add(new Option() { Key = "SMS_OPERATE_CLOSECONT", Title = "SMS_OPERATE_CLOSECONT" });
            __lst.Add(new Option() { Key = "SMS_OPERATE_ADDCAPITAL", Title = "SMS_OPERATE_ADDCAPITAL" });
            __lst.Add(new Option() { Key = "SMS_OPERATE_SETTLE_CU", Title = "SMS_OPERATE_SETTLE_CU" });
            __lst.Add(new Option() { Key = "SMS_OPERATE_SETTLEPROCESS", Title = "SMS_OPERATE_SETTLEPROCESS" });
            __lst.Add(new Option() { Key = "SMS_OPERATE_DAILY", Title = "SMS_OPERATE_DAILY" });
            __lst.Add(new Option() { Key = "SMS_ROLLING_CASH", Title = "SMS_ROLLING_CASH" });
            __lst.Add(new Option() { Key = "SMS_FOREIGN_OPEN", Title = "SMS_FOREIGN_OPEN" });
            __lst.Add(new Option() { Key = "SMS_FOREIGN_OPENCONT", Title = "SMS_FOREIGN_OPENCONT" });
            __lst.Add(new Option() { Key = "SMS_FOREIGN_CLOSE", Title = "SMS_FOREIGN_CLOSE" });
            __lst.Add(new Option() { Key = "SMS_FOREIGN_CLOSECONT", Title = "SMS_FOREIGN_CLOSECONT" });
            __lst.Add(new Option() { Key = "SMS_FOREIGN_ADDCAPITAL", Title = "SMS_FOREIGN_ADDCAPITAL" });
            __lst.Add(new Option() { Key = "SMS_FOREIGN_SETTLE_CU", Title = "SMS_FOREIGN_SETTLE_CU" });
            __lst.Add(new Option() { Key = "SMS_FOREIGN_SETTLEPROCESS", Title = "SMS_FOREIGN_SETTLEPROCESS" });
            __lst.Add(new Option() { Key = "SMS_BPLAY_OPEN", Title = "SMS_BPLAY_OPEN" });
            __lst.Add(new Option() { Key = "SMS_BPLAY_OPENCONT", Title = "SMS_BPLAY_OPENCONT" });
            __lst.Add(new Option() { Key = "SMS_BPLAY_CLOSE", Title = "SMS_BPLAY_CLOSE" });
            __lst.Add(new Option() { Key = "SMS_BPLAY_CLOSECONT", Title = "SMS_BPLAY_CLOSECONT" });
            __lst.Add(new Option() { Key = "SMS_BPLAY_ADDCAPITAL", Title = "SMS_BPLAY_ADDCAPITAL" });
            __lst.Add(new Option() { Key = "SMS_BPLAY_SETTLE_CU", Title = "SMS_BPLAY_SETTLE_CU" });
            __lst.Add(new Option() { Key = "SMS_BPLAY_SETTLEPROCESS", Title = "SMS_BPLAY_SETTLEPROCESS" });
            __lst.Add(new Option() { Key = "SMS_ACCOUNTTYPE", Title = "SMS_ACCOUNTTYPE" });
            __lst.Add(new Option() { Key = "SMS_BECOMESHAREHOLDER", Title = "SMS_BECOMESHAREHOLDER" });
            __lst.Add(new Option() { Key = "SMS_MONTH_END_SETTLE, ", Title = "SMS_MONTH_END_SETTLE, " });
            __lst.Add(new Option() { Key = "SMS_BONUSPOINTS,     ", Title = "SMS_BONUSPOINTS,     " });
            __lst.Add(new Option() { Key = "SMS_DRINKBF", Title = "SMS_DRINKBF" });
            __lst.Add(new Option() { Key = "SMS_DRINKBF_OUTSTANDING", Title = "SMS_DRINKBF_OUTSTANDING" });
            __lst.Add(new Option() { Key = "SMS_TELB_NEWCUSTOMER", Title = "SMS_TELB_NEWCUSTOMER" });
            __lst.Add(new Option() { Key = "SMS_TELB_RESETPW", Title = "SMS_TELB_RESETPW" });
			__lst.Add(new Option() { Key = "SMS_TELB_RESENDPW", Title = "SMS_TELB_RESENDPW" });
			__lst.Add(new Option() { Key = "SMS_TELB_BUYCHIP", Title = "SMS_TELB_BUYCHIP" });
            __lst.Add(new Option() { Key = "SMS_TELB_EXIT", Title = "SMS_TELB_EXIT" });
            __lst.Add(new Option() { Key = "SMS_TELB_OTBUYCHIP", Title = "SMS_TELB_OTBUYCHIP" });
            __lst.Add(new Option() { Key = "SMS_INTRODUCE_FOLLOWSTAFF", Title = "SMS_INTRODUCE_FOLLOWSTAFF" });
            __lst.Add(new Option() { Key = "SMS_AGENT_SPECIALCREATE", Title = "SMS_AGENT_SPECIALCREATE" });
            __lst.Add(new Option() { Key = "SMS_AGENT_SPECIALCREATE_REMIND", Title = "SMS_AGENT_SPECIALCREATE_REMIND" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}