using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetKPICommSetRt : BaseRt {

        [DataMember]
        public List<GetKPICommSetResult> pData { get; set; }

    }
}
