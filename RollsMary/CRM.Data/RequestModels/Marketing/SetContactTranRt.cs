using CRM.Data.DataContext.MarketingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
		[DataContract]
    public class SetContactTranRt : BaseRt {

        [DataMember]
        public List<GetContactTranResult> wLst { get; set; }
    }
}
