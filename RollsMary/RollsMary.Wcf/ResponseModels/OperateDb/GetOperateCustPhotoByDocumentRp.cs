using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateCustPhotoByDocumentRp : BaseListRp {

        [DataMember]
        public List<GetOperateCustPhotoByDocumentResult> wLst { get; set; }

    }
}