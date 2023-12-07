using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetCRMLookUpRt : BaseListRt {        
        [DataMember]
        public string pType { get; set; }
        [DataMember]
        public string pCode { get; set; }
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public string pTitle { get; set; }
        [DataMember]
        public string pActive { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }

    }
}
