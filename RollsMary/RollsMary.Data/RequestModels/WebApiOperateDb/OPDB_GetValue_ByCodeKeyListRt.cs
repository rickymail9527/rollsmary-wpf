using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_ByCodeKeyListRt : BaseRt {
        [DataMember]
        public List<OpCodeKeyModel> pOpKeyList { get; set; }
    }
}
