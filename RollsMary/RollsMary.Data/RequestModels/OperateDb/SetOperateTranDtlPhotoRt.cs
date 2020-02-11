using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class SetOperateTranDtlPhotoRt : BaseRt {

        [DataMember]
        public List<GetOperateTranDtlPhotoLstResult> pPhotoDtlList { get; set; }

        [DataMember]
        public char pActionType { get; set; } // I/U/D

        [DataMember]
        public int? pMainCompNo { get; set; }

        [DataMember]
        public string pNonceToken { get; set; }
    }
}