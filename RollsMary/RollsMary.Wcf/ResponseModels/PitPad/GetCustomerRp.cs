using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCustomerRp : BaseListRp {

        [DataMember]
        public List<GetCustomer_PLACEResult> wLst { get; set; }
    }
}