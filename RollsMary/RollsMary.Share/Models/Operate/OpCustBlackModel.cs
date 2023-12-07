using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OpCustBlackModel {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string AgentDisplay { get; set; }
        [DataMember]
        public long CustomerID { get; set; }
        [DataMember]
        public string CustCName { get; set; }

        [DataMember]
        public string IsFromParam { get; set; }

        [DataMember]
        public string NickName { get; set; }



    }
}
