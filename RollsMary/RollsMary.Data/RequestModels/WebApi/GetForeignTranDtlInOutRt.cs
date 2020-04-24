using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetForeignTranDtlInOutRt : BaseListRt {

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pForeignTourNo { get; set; }
    }
}