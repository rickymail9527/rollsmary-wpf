using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetCreditTranCapitalAmtRp : BaseListRp {

        [DataMember]
        public List<GetCreditTranCapitalAmtResult> wLst { get; set; }
    }
}