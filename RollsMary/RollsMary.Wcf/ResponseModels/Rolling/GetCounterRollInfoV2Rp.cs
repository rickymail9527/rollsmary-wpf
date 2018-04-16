using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    /// <summary>
    /// Menu:轉碼->櫃數表V2-->ListView轉碼列表
    /// Old Code: Wcf.QuerySP.cs-> GetCounterRollInfoV2
    /// </summary>
    [DataContract]
    public class GetCounterRollInfoV2Rp : BaseListRp {

          [DataMember]
        public List<GetCounterRollInfoV2Result> wLst { get; set; }

    }
}