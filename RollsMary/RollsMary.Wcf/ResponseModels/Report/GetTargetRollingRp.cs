using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetTargetRollingRp : BaseRp {

        [DataMember]
        public List<GetTargetRollingResult> mLst { get; set; }
    }
}