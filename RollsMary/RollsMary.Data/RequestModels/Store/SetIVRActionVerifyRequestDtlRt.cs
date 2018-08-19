using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class SetIVRActionVerifyRequestDtlRt : BaseRt {
        [DataMember]
        public List<GetIVRActionVerifyRequestDtlByRid_StoreResult> pData { get; set; }
    }
}
