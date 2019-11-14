using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetParamListRp : BaseRp {

        [DataMember]
        public List<GetParamListResult> mLst { get; set; }
    }
}