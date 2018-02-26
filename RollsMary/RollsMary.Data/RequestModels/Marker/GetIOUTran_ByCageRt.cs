using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    /// <summary>
    ///MarkerLst 貸款管理/個人貸款管理列表
    ///OldView: vwIOUTran
    ///OldCode:1.Wcf.Views.cs -> GetVwIOUTranByCage(string CageCodeIn, string TranType)  & 2.Rollex.Views.Marker.MarkerLst.xaml.cs  --> LoadData
    /// </summary>
    [DataContract]
    public class GetIOUTran_ByCageRt : BaseListRt {

        [DataMember]
        public string pAllLevelAgentCodeIn { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public decimal? pPendingAmount { get; set; }

        [DataMember]
        public string pIOUType { get; set; }

        [DataMember]
        public DateTime? pCurDateFrom { get; set; }

        [DataMember]
        public DateTime? pCurDateTo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pCompLocation { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pTranType { get; set; }
    }
}