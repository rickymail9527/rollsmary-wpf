using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetCompNameList_ByCompNoListRp : BaseRp {

        [DataMember]
        public List<GetCompNameList_ByCompNoListResult> mLst { get; set; }
    }
}