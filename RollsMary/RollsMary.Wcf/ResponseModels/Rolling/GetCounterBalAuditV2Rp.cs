using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    /// <summary>
    /// Menu:轉碼->櫃數表V2-->帳戶日結表
    /// Old Code:Wcf.QuerySP.cs-> GetCounterBalAuditV2
    /// </summary>
    [DataContract]
    public class GetCounterBalAuditV2Rp : BaseListRp {

          [DataMember]
        public List<GetCounterBalAuditV2Result> wLst { get; set; }
    }
}