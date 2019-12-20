using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetCountryCodeRp : BaseListRp {

        [DataMember]
        public List<GetCountryCodeResult> wLst { get; set; }
    }
}