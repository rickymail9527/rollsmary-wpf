using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPersonTravelDocLstRt : BaseListRt {
        [DataMember]
        public long pPersonRID { get; set; }

        [DataMember]
        public string pIDType { get; set; }

        [DataMember]
        public string pIDNo { get; set; }

        [DataMember]
        public char pStatus { get; set; }
    }

}
