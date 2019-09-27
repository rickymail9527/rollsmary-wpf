using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class SetOperateCompDtlRt : BaseRt {

        [DataMember]
        public List<GetOperateCompDtlResult> pCompDtl { get; set; }

        [DataMember]
        public char pActionType { get; set; } // I/U/D

        [DataMember]
        public int? pMainCompNo { get; set; }

        [DataMember]
        public string pNonceToken { get; set; }
    }
}