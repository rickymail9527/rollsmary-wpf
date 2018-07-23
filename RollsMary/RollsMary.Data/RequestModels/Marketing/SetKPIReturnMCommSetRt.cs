
using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class SetKPIReturnMCommSetRt : BaseRt {

        [DataMember]
        public List<GetKPIReturnMCommSetResult> pData { get; set; }
    }
}