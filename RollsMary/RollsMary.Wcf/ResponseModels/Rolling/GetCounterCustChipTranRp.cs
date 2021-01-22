using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    /// <summary>
    /// Menu:轉碼->櫃數表V2-->ListView轉碼列表
    /// Old Code: Wcf.QuerySP.cs-> GetCounterCustChipTran
    /// </summary>
    [DataContract]
    public class GetCounterCustChipTranRp : BaseListRp {

        [DataMember]
        public List<GetCounterCustChipTranResult> wLst { get; set; }

    }
}