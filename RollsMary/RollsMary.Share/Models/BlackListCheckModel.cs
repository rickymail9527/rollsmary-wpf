using System;

namespace RollsMary.Share.Models {
    public class BlackListCheckModel {

        public string LogType { get; set; }

        public string AgentCodeIn { get; set; }

        public string CustFromDB { get; set; }

        public long? CustomerRID { get; set; }

        public string CustName { get; set; }

        public string CustIDNo { get; set; }
        public DateTime? CustBirthDate { get; set; }
    }
}
