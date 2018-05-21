using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class ActionLyncsonReportRt : BaseRt {

        [DataMember]
        public List<GetLyncsonReportResult> pLst { get; set; }
    }
}