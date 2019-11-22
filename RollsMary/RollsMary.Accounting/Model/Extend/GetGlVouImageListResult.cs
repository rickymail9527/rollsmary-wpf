using System;

namespace RollsMary.Accounting.AccountingService {
    public partial class GetGlVouImageListResult {
        public byte[] wImageByteArray {
            get {
                return Convert.FromBase64String(wData ?? "");
            }
        }
    }
}
