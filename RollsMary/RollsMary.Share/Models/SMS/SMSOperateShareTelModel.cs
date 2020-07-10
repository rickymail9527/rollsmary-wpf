namespace RollsMary.Share.Models.SMS {
    /// <summary>
    ///對應 [dbo].[spqGetSMSOperateShareTelLst]所有的Field
    /// </summary>
    public class SMSOperateShareTelModel {
        public System.Nullable<long> rowID { get; set; }

        public System.Nullable<long> wOperateCompRID { get; set; }

        public string wCompCName { get; set; }

        public string wType { get; set; }

        public string wAgentCodeIn { get; set; }


        private string __wShareCName;
        public string wShareCName {
            get {
                return Utils.GetSMSMaskClientName(__wShareCName);
            }
            set {
                __wShareCName = value;
            }
        }

        public string wTelSMS { get; set; }

        public string wSMSLanguage { get; set; }

        public string wIsSMSShowAllRatio { get; set; }

        public string wIsSMSShowAgent { get; set; }
        public string wIsManagement { get; set; }
        public string wCompPortionStr { get; set; }

        public string wOperateAgent { get; set; }


        private string __wCustomerCName;
        public string wCustomerCName {
            get {
                return Utils.GetSMSMaskClientName(__wCustomerCName, true);
            }
            set {
                __wCustomerCName = value;
            }
        }
        public string wRemark { get; set; }

        public string wIsNewOpen { get; set; }

        public System.Nullable<int> wNewSeqNo { get; set; }
    }
}
