using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetForeignTranSettleByTourNoRt : BaseListRt {

        [DataMember]
        public string pForeignTourNo { get; set; }
    }
}