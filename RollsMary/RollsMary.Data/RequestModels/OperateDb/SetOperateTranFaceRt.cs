using RollsMary.Share.Models.Operate;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class SetOperateTranFaceRt : Share.Models.BaseRt {
        [DataMember]
        public long pOperateTranDtlRID { get; set; }
        [DataMember]
        public List<OpFaceModel> pFaceData { get; set; }

    }
}
