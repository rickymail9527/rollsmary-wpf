using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CRMSMSTypeLst {
        private static List<Option> _lst = new List<Option>();

        static CRMSMSTypeLst() {
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING.ToString(), Title = Lang.SMS_CRM_ADDITIONALEXPENSESBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING_CANCEL });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING_UPDATE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER.ToString(), Title = Lang.SMS_CRM_AIRTICKETBOOKING_WAIT_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_WAIT.ToString(), Title = Lang.SMS_CRM_AIRTICKETSTANDBY });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_REFUND.ToString(), Title = Lang.SMS_CRM_AIRTICKETCLIENT_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_CHECKINBOOKING.ToString(), Title = Lang.SMS_CRM_CHECKINBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_CHECKINBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_CHECKINBOOKING_CANCEL });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_CHECKINBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_CHECKINBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_FERRYBOOKING.ToString(), Title = Lang.SMS_CRM_FERRYBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_FERRYBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_FERRYBOOKING_CANCEL });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_FERRYBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_FERRYBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING.ToString(), Title = Lang.SMS_CRM_HELIBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_CHARTER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_REFUND.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_CHARTER_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_UPDATE.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_CHARTER_UPDATE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HELIBOOKING_UPDATE.ToString(), Title = Lang.SMS_CRM_HELIBOOKING_UPDATE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_HOTELCHANGE.ToString(), Title = Lang.SMS_CRM_HOTELCHANGE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_LEADINGBOOKING.ToString(), Title = Lang.SMS_CRM_LEADINGBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_LEADINGBOOKING_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_LEADINGBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_LEADINGBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING.ToString(), Title = Lang.SMS_CRM_PICKUPDROPOFFBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_PICKUPDROPOFFBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING.ToString(), Title = Lang.SMS_CRM_PRIVATEPLANEBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_PRIVATEPLANEBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE.ToString(), Title = Lang.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING.ToString(), Title = Lang.SMS_CRM_RESTAURANTBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_RESTAURANTBOOKING_CANCEL.ToString(), Title = Lang.SMS_CRM_RESTAURANTBOOKING_CANCEL });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_COLLECTKEY.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_COLLECTKEY });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_ROOMBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER.ToString(), Title = Lang.SMS_CRM_ROOMBOOKINGAGENCY_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_SHOWBOOKING.ToString(), Title = Lang.SMS_CRM_SHOWBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_SHOWBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_SHOWBOOKING_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMIND.ToString(), Title = Lang.SMS_CRM_SHOWBOOKING_REMIND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_SHOWBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_SHOWBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING.ToString(), Title = Lang.SMS_CRM_TOURGUIDEBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_TOURGUIDEBOOKING_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_TOURGUIDEBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING.ToString(), Title = Lang.SMS_CRM_TRAVELPACKAGEBOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER.ToString(), Title = Lang.SMS_CRM_TRAVELPACKAGEBOOKING_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_VISABOOKING.ToString(), Title = Lang.SMS_CRM_VISABOOKING });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_VISABOOKING_REFUND.ToString(), Title = Lang.SMS_CRM_VISABOOKING_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_INVENTORY_PURCHASE.ToString(), Title = Lang.SMS_CRM_INVENTORY_PURCHASE });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN.ToString(), Title = Lang.SMS_CRM_INV_CUSTWINLOSS_OPEN });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER.ToString(), Title = Lang.SMS_STORE_CRM_CASHTRANSFER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER_REFUND.ToString(), Title = Lang.SMS_STORE_CRM_CASHTRANSFER_REFUND });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER.ToString(), Title = Lang.SMS_CRM_PURCHASE_REMINDER });
            _lst.Add(new Option() { Key = SMSTemplateType.SMS_CRM_DEPTRESPROOM.ToString(), Title = Lang.SMS_CRM_DEPTRESPROOM });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}