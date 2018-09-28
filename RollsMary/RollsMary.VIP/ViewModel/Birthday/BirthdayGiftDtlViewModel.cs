using Microsoft.Win32;
using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Resources;
using System.Data.Linq;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.VIP.ViewModel.Birthday {
    public class BirthdayGiftDtlViewModel : MvvmObserver {
        public BirthdayGiftDtlViewModel(long pRowID, long pBirthdayRid, long? pDocumentRid, char pActionType) {
            this.RowID = pRowID;
            this.BirthdayRid = pBirthdayRid;
            this.DocumentRid = pDocumentRid.GetValueOrDefault(0);
            this.ActionType = pActionType;
        }

        [JsonIgnore]
        public long RowID { get; }

        [JsonIgnore]
        public long BirthdayRid { get; }

        // 禮物圖片
        [JsonIgnore]
        public long DocumentRid { get; }

        [JsonIgnore]
        public char ActionType { get; }

        private bool __isEditabled = true;
        [JsonIgnore]
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        [JsonIgnore]
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        // 送禮原因
        private string __giftReason;
        public string GiftReason {
            get { return __giftReason; }
            set { this.SetValue(ref __giftReason, value); }
        }

        // 性別（不可修改）
        private string __gender;
        [JsonIgnore]
        public string Gender {
            get { return __gender; }
            set { this.SetValue(ref __gender, value); }
        }

        // 預算代幣
        private string __budgetCurrency;
        public string BudgetCurrency {
            get { return __budgetCurrency; }
            set { this.SetValue(ref __budgetCurrency, value); }
        }

        // 預算
        private decimal? __budgetAmt;
        public decimal? BudgetAmt {
            get { return __budgetAmt; }
            set {
                __budgetAmt = value;
                this.NotifyPropertyChanged(nameof(BudgetAmt));
            }
        }

        // 禮物圖片名稱
        private string __imageName;
        public string ImageName {
            get { return __imageName; }
            set { this.SetValue(ref __imageName, value); }
        }

        // 禮物圖片
        private ImageSource __imageSource;
        [JsonIgnore]
        public ImageSource ImageSource {
            get { return __imageSource; }
            private set { this.SetValue(ref __imageSource, value); }
        }

        // 禮物圖片二進制
        private Binary __imageData;
        public Binary ImageData {
            get { return __imageData; }
            set {
                this.SetValue(ref __imageData, value);
                this.ImageSource = this.ConverteToBitmapImage(value?.ToArray());
            }
        }

        // 禮物描述
        private string __giftDescription;
        public string GiftDescription {
            get { return __giftDescription; }
            set { this.SetValue(ref __giftDescription, value); }
        }

        // 價值貨幣
        private string __costCurrency;
        public string CostCurrency {
            get { return __costCurrency; }
            set { this.SetValue(ref __costCurrency, value); }
        }

        // 禮物價值
        private decimal? __costAmt;
        public decimal? CostAmt {
            get { return __costAmt; }
            set {
                __costAmt = value;
                this.NotifyPropertyChanged(nameof(CostAmt));
            }
        }

        // 接觸方式
        private string __contactWay;
        public string ContactWay {
            get { return __contactWay; }
            set { this.SetValue(ref __contactWay, value); }
        }

        // 電話
        private string __telNumber;
        public string TelNumber {
            get { return __telNumber; }
            set { this.SetValue(ref __telNumber, value); }
        }

        // WeChat
        private string __weChatNumber;
        public string WeChatNumber {
            get { return __weChatNumber; }
            set { this.SetValue(ref __weChatNumber, value); }
        }

        // WeChat NickName
        private string __weChatName;
        public string WeChatName {
            get { return __weChatName; }
            set { this.SetValue(ref __weChatName, value); }
        }

        private string __whatsappNumber;
        public string WhatsappNumber {
            get { return __whatsappNumber; }
            set { this.SetValue(ref __whatsappNumber, value); }
        }

        // 生日客戶資料來源
        private string __birthdaySource;
        public string BirthdaySource {
            get { return __birthdaySource; }
            set { this.SetValue(ref __birthdaySource, value); }
        }

        // 備註
        private string __remark;
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        #region 上傳圖片
        private string __fileName = null;
        private byte[] __imageBuffer = null;

        public void Image_Loaded(object sender, RoutedEventArgs e) {
            var _img = sender as Image;
            if (_img != null) {
                _img.Source = this.ConverteToBitmapImage(this.ImageData?.ToArray());
            }
        }

        public void FileName_Loaded(object sender, RoutedEventArgs e) {
            var _fileName = sender as TextBox;
            if (_fileName != null)
                _fileName.Text = this.ImageName;
        }

        public void SelectImage(Window Owner, Image Thumbnail, TextBox FileName) {
            var ofd = new OpenFileDialog();
            ofd.Filter = "Imge|*.jpg;*.png;*bmp";
            ofd.Multiselect = false;
            ofd.Title = Lang.txtUploadImage;
            if (ofd.ShowDialog(Owner) == true) {
                __fileName = Path.GetFileName(ofd.FileName);
                __imageBuffer = File.ReadAllBytes(ofd.FileName);

                FileName.Text = __fileName;
                Thumbnail.Source = this.ConverteToBitmapImage(__imageBuffer);
            }
        }

        public void SaveImage(bool isSave) {
            if (isSave) {
                this.ImageName = __fileName;
                this.ImageData = new Binary(__imageBuffer);
            }

            __fileName = null;
            __imageBuffer = null;
        }

        private BitmapImage ConverteToBitmapImage(byte[] _fileData) {
            if (_fileData?.Length > 0) {
                var ms = new MemoryStream(_fileData);
                ms.Seek(0, SeekOrigin.Begin);
                var _img = new BitmapImage();
                _img.BeginInit();
                _img.StreamSource = ms;
                _img.EndInit();

                return _img;
            } else {
                return null;
            }
        }
        #endregion


    }
}
