using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class CheckOperateGameSiteRp : BaseListRp {
        [DataMember]
        public bool wReturn { get; set; }
    }
}