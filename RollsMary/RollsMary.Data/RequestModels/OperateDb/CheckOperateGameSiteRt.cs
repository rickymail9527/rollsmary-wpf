using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class CheckOperateGameSiteRt : BaseListRt {

        [DataMember]
        public string pGameSite { get; set; }
    }
}
