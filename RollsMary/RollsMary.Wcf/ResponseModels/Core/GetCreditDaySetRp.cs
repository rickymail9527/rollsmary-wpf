using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCreditDaySetRp : BaseListRp {

        [DataMember]
        public List<GetCreditDaySetResult> wLst { get; set; }
    }
}