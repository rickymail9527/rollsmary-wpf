using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetExpTranByRowId_ForCRMRt : BaseListRt {

        [DataMember]
        public long? pRowId { get; set; }

        [DataMember]
        public string pReferId { get; set; }
    }
}