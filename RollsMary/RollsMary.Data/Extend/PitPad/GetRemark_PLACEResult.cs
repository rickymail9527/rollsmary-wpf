using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.PitPadContext {

    public partial class GetRemark_PLACEResult {
        private string __recordState;

        [DataMember]
        public string RecordState {
            get { return __recordState; }
            set { __recordState = value; }
        }

        private bool __IsBuyChip = false;
        /// <summary>
        /// R#21630, IPad 買碼(wIsBuyChip=true),彈去場面本金備註輸入, save完同時加1條record落錶紙table(必定係泥碼)
        /// </summary>
        [DataMember]
        public bool IsBuyChip {
            get { return __IsBuyChip; }
            set { __IsBuyChip = value; }
        }

        private long __wUpdBy;
        [DataMember]
        public long wUpdBy {
            get { return __wUpdBy; }
            set { __wUpdBy = value; }
        }

        private string __wStatus;

        [DataMember]
        public string wStatus {
            get { return __wStatus; }
            set { __wStatus = value; }
        }


        // Task #38387 場面app修改ver3_場面管理->客人詳細 增加IPAD本金備註和IPAD離枱備註 20171013
        private string __wRemark;
        [DataMember]
        public string wRemark {
            get { return __wRemark; }
            set { __wRemark = value; }
        }

    }
}