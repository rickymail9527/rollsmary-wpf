using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCustomerUCRp : BaseListRp {

        [DataMember]
        public List<GetCustomer_UserControlResult> wCustomerLst { get; set; }
    }
}