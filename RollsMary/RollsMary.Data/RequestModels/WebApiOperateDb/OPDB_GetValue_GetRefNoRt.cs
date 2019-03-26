using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_GetRefNoRt : BaseRt {
        [DataMember]
        public List<OpRefNoModel> pOpRefNoList { get; set; }
    }
}
