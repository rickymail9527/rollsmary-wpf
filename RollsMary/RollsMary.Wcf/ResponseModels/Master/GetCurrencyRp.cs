using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetCurrencyRp : BaseListRp {

        [DataMember]
        public List<GetCurrencyResult> mLst { get; set; }
    }
}