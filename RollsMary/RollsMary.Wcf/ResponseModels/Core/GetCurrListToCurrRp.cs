using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCurrListToCurrRp : BaseRp {

        [DataMember]
        public List<GetCurrListToCurrResult> wLst { get; set; }
    }
}