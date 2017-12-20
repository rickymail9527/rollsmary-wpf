using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class ERollTranRecordInsertXMLRt : BaseRt {

        [DataMember]
        public List<GetRollTranDtlByTranNoResult> pData { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public NationModel pNationModel { get; set; }
    }
}