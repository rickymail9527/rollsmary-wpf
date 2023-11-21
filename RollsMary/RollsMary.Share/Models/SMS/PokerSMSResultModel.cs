using System;

namespace RollsMary.Share.Models.SMS {

    public class PokerSMSResultModel {
        public long RowID { get; set; }




        private string __AgentCName;
        public string AgentCName {
            get {
                return Utils.GetSMSMaskClientName(__AgentCName);
            }
            set {
                __AgentCName = value;
            }
        }

        public string AgentCode { get; set; }

        public string AgentCodeIn { get; set; }



        private string __AgentEName;
        public string AgentEName {
            get {
                return Utils.GetSMSMaskClientName(__AgentEName);
            }
            set {
                __AgentEName = value;
            }
        }


        public string TelNo { get; set; }

        public string ExtraTelNo { get; set; }

        public string Message { get; set; }

        public DateTime CurDateTime { get; set; }

        public string Lang { get; set; }

        public string AgentCode_Display { get; set; }

    }
}
