using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_ByTableCodeKeyListRt : BaseRt {
        [DataMember]
        public List<OpTableCodeKeyModel> pOpTableKeyList { get; set; }
    }
}
