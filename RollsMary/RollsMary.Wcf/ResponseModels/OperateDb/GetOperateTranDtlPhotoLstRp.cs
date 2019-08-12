using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateTranDtlPhotoLstRp : BaseListRp {
        [DataMember]
        public List<GetOperateTranDtlPhotoLstResult> wLst { get; set; }

        [DataMember]
        public List<byte[]> wByteFileLst { get; set; }      
    }
}