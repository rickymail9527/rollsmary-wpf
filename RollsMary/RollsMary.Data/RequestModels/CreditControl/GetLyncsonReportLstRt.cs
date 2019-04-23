using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetLyncsonReportLstRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public string pCity { get; set; }
        [DataMember]
        public long pLyncsonRID { get; set; }
        [DataMember]
        public string pProvince { get; set; }
        [DataMember]
        public string pPersonID { get; set; }
        [DataMember]
        public string pName { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pStatus { get; set; }



    }
}