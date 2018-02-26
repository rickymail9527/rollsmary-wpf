using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class SetOperateTranDtlPhotoRp : BaseListRp {

        [DataMember]
        public List<SetOperateTranDtlPhotoResult> wLst { get; set; }
    }
}