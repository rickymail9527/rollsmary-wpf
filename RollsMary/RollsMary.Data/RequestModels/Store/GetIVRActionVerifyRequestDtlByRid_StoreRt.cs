using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetIVRActionVerifyRequestDtlByRid_StoreRt : BaseRt {
        [DataMember]
        public long pIVRActionVerifyRequestRowId { get; set; }
    }
}
