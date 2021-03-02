using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentSummaryPhotoRp : BaseListRp {
        [DataMember]
        public List<GetAgentSummaryPhotoResult> wLst { get; set; }

        [DataMember]
        public List<byte[]> wByteFileLst { get; set; }
    }


}