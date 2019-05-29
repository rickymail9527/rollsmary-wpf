using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetByRowIdRt : BaseRt {

        [DataMember]
        public long RowID { get; set; }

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