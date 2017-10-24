using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.OperateDbContext {

    public partial class GetOperateTranStaffResult {
        private string __wConvertStatus;

        [DataMember]
        public char wConvertStatus {
            get {
                if (wStatus == 'P' || wStatus == 'E')
                    return 'Y';
                else
                    return 'N';
            }
            set { }
        }

        [DataMember]
        public Nullable<DateTime> wConvertStartDt {
            get {
                if (wStatus == 'P' || wStatus == 'E' || wStatus == 'R')
                    return null;
                else
                    return wStartDt;
            }
            set { }
        }

        private string __wConvertEndStatus;

        [DataMember]
        public char wConvertEndStatus {
            get {
                if (wStatus == 'O' || wStatus == 'S')
                    return 'Y';
                else
                    return 'N';
            }
            set { }
        }
    }
}