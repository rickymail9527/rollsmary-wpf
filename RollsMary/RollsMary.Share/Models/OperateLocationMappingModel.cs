using System;
using System.Runtime.Serialization;

namespace RollsMary.Share.Models {

    [DataContract]
    public class OperateLocationMappingModel : BaseRt {

        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public long wLocationGrpRid { get; set; }

        [DataMember]
        public string wPlaceCode { get; set; }

        [DataMember]
        public string bSort { get; set; }

        /// <summary>
        /// 分頁的頁碼
        /// </summary>
        private int _bPageNum;

        [DataMember]
        public int bPageNum { get { return _bPageNum == 0 ? 1 : _bPageNum; } set { _bPageNum = value; } }

        /// <summary>
        /// 分頁中一頁的行數
        /// </summary>
        private int _bPageSize;

        [DataMember]
        public int bPageSize { get { return _bPageSize == 0 ? 20 : _bPageSize; } set { _bPageSize = value; } }



    }
}
