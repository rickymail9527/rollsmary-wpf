using System;
using System.Runtime.Serialization;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.DataContext.PlaceContext {

    public partial class GetCustWinLossTranByCompResult {
        private int __wDaysCreated = 999;

        [DataMember]
        public int wDaysCreated {
            get {
                if (wCreateDate == null)
                    return 999;
                return DateTime.UtcNow.AddHours(8).Subtract(wCreateDate.Value).Days;
            }
            set { __wDaysCreated = value; }
        }

        private string __wAgentCardCode = "";
        [DataMember]
        public string wAgentCardCode {
            get {
                return string.Format("{0}{1}", wAgentCode_Display, wCardCode);
            }

            set { __wAgentCardCode = value; }
        }

        private BitmapImage _wMDBossPhotoImage;

        [DataMember]
        public BitmapImage wMDBossPhotoImage {
            get {

                return _wMDBossPhotoImage;
            }
            set {
                _wMDBossPhotoImage = value;
            }
        }

        private string _wMDBossNickNameDisplay;
        [DataMember]
        public string wMDBossNickNameDisplay {
            get {
                if (!string.IsNullOrEmpty(wMDBossNickName))
                    _wMDBossNickNameDisplay = "(" + wMDBossNickName + ")";

                return _wMDBossNickNameDisplay;
            }
            set { _wMDBossNickNameDisplay = value; }
        }

    }
}