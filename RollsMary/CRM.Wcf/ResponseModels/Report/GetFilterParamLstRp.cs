using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetFilterParamLstRp : BaseRp {

        [DataMember]
        public List<GetParamListResult> wLst { get; set; }
    }
}