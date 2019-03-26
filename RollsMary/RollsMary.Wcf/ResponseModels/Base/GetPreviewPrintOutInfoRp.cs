using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetPreviewPrintOutInfoRp : BaseListRp {

        [DataMember]
        public List<GetPreviewPrintOutInfoResult> wLst { get; set; }
    }
}