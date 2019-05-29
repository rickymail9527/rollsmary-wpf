using Microsoft.Win32;
using Microstar.Navigator.MvvmSharp;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System.Data.Linq;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.VIP.ViewModel.Birthday {
    public class BirthdayGiftDtlViewModel : MvvmObserver {
        /// <summary>
        /// 
        /// </summary>
        /// <param name="pRowID">eBirthdayGift.RowID</param>
        /// <param name="pBirthdayRid">eBirthday.RowID</param>
        /// <param name="pDocumentRid">eDocument.RowID</param>
        /// <param name="pActionType">I/U</param>
        public BirthdayGiftDtlViewModel(long pRowID, long pBirthdayRid, long? pDocumentRid, char pActionType) {
            this.RowID = pRowID;
            this.BirthdayRid = pBirthdayRid;
            this.DocumentRid = pDocumentRid.GetValueOrDefault(0);
            this.ActionType = pActionType;
        }

        // eBirthdayGift.RowID
        [JsonIgnore]
        public long RowID { get; }

        // eBirthday.RowID
        [JsonIgnore]
        public long BirthdayRid { get; }

        // 禮物圖片 eDocument.RowID
        [JsonIgnore]
        public long DocumentRid { get; private set; }

        // 更新類型，DB自動生成（如果是新生日記錄ActionType = 'I'，否則ActionType = 'U'）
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
                this.NotifyPropertyChanged(nameof(BudgetAmt)); // 不要刪除這句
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
                this.NotifyPropertyChanged(nameof(CostAmt)); // 不要刪除這句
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

        // Whatsapp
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
        // 選擇圖片臨時緩存，未Click '上傳' Button前
        private string __fileName = null;
        private byte[] __imageBuffer = null;

        // 是否已經加載過禮物原圖，加載過一次就不再加載
        private bool __isOrgImageLoaded;
        public bool IsOrgImageLoaded {
            get { return __isOrgImageLoaded; }
            private set { this.SetValue(ref __isOrgImageLoaded, value); }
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
                this.ImageSource = this.ConverteToBitmapImage(value);
            }
        }

        // 只能用賦值的方式，不能用編寫的方式，因為BirthdayGift和上傳界面共用ImageSource
        public async void Image_Loaded(object sender, RoutedEventArgs e) {
            var _img = sender as Image;
            if (_img != null) {
                // 先加載原圖，再顯示原圖
                await this.LoadBirthdayGiftImage();

                _img.Source = this.ConverteToBitmapImage(this.ImageData?.ToArray());
            }
        }

        // 只能用賦值的方式，不能用編寫的方式，因為BirthdayGift和上傳界面共用ImageSource
        public void FileName_Loaded(object sender, RoutedEventArgs e) {
            var _fileName = sender as TextBox;
            if (_fileName != null)
                _fileName.Text = this.ImageName;
        }

        // 選擇禮物圖片，只能選擇一張，保存到臨時緩存，Click '上傳' 再Update到BirthdayGift，否則如果不Click上傳，恢復唔返原來的圖片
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

        // 刪除禮物圖片
        public void RemoveImage(Image Thumbnail, TextBox FileName) {
            if (MessageBox.Show(Lang.msgAskConfirmDelFile, string.Empty, MessageBoxButton.YesNo) == MessageBoxResult.Yes) {
                FileName.Text = string.Empty;
                Thumbnail.Source = null;

                this.ImageName = string.Empty;
                this.ImageData = null;
            }
        }

        // Update到BirthdayGift，未真正保存到DB，要係main record click save才會真正保存
        public void SaveImage(bool isSave) {
            if (isSave && !string.IsNullOrWhiteSpace(__fileName) && __imageBuffer?.Length > 0) {
                this.ImageName = __fileName;
                this.ImageData = new Binary(__imageBuffer);
                this.DocumentRid = 0; // reset rowid，重新上傳圖片，delete佐舊嘅圖片
            }

            __fileName = null;
            __imageBuffer = null;
        }

        private BitmapImage ConverteToBitmapImage(Binary _fileData) {
            if (_fileData?.Length > 0) {
                var ms = new MemoryStream(_fileData.ToArray());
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

        // 生日禮物原圖加載
        public async Task LoadBirthdayGiftImage() {
            // 有縮略圖且原圖未加載過
            if (this.RowID > 0 && this.ImageSource != null && !this.IsOrgImageLoaded) {
                var _rt = new GetDocumentForVIPRt {
                    pRefRid = this.RowID,
                    pRefTable = "eBirthdayGift"
                };
                var _rp = await Task.Run(() => new VIPRepository().GetDocumentForVIP(_rt));

                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        var _buffer = _rp.wLst.FirstOrDefault(item => item.wSizeType == 'O')?.wFileData;
                        if (_buffer?.Length > 0) {
                            this.ImageData = _buffer;
                            this.IsOrgImageLoaded = true;
                        }
                    }
                } else {
                    if (_rp != null)
                        Message.Show(DialogType.Error, _rp.msg);
                }
            }
        }

        // 使用系統自帶圖片瀏覽器打開禮物原圖
        public async void OpenImage(object sender, RoutedEventArgs e) {
            string _imageName;
            Binary _imageData;

            if (!string.IsNullOrWhiteSpace(__fileName) && __imageBuffer?.Length > 0) {
                _imageName = __fileName;
                _imageData = new Binary(__imageBuffer);
            } else {
                await this.LoadBirthdayGiftImage();

                _imageName = this.ImageName;
                _imageData = this.ImageData;
            }

            if (!string.IsNullOrWhiteSpace(_imageName) && _imageData?.Length > 0) {
                var _path = Path.Combine(System.Environment.GetEnvironmentVariable("TEMP"), _imageName);

                if (File.Exists(_path))
                    File.Delete(_path);

                using (var _fs = new FileStream(_path, FileMode.Create)) {
                    var _buffer = _imageData.ToArray();
                    _fs.Write(_buffer, 0, _buffer.Length);
                }

                if (File.Exists(_path)) {
                    var _process = new Process {
                        StartInfo = new ProcessStartInfo {
                            FileName = _path
                        }
                    };
                    _process.Start();
                }
            }
        }
        #endregion
    }
}
