using Microsoft.Win32;
using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Resources;
using System;
using System.ComponentModel.DataAnnotations;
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

        public long RowID { get; }

        public long BirthdayRid { get; }

        public long DocumentRid { get; }

        public char ActionType { get; }

        private string __giftReason;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtBirthdayGiftReason))]
        public string GiftReason {
            get { return __giftReason; }
            set { this.SetValue(ref __giftReason, value); }
        }

        private string __gender;
        public string Gender {
            get { return __gender; }
            set { this.SetValue(ref __gender, value); }
        }

        private string __budgetCurrency;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.global_txtCurrency))]
        public string BudgetCurrency {
            get { return __budgetCurrency; }
            set { this.SetValue(ref __budgetCurrency, value); }
        }

        private decimal? __budgetAmt;
        [Required(ErrorMessage = nameof(Lang.txtBirthdayGiftBudgetAmt))]
        [Range(0, double.MaxValue, ErrorMessage = nameof(Lang.txtBirthdayGiftBudgetAmt))]
        public decimal? BudgetAmt {
            get { return __budgetAmt; }
            set { this.SetValue(ref __budgetAmt, value); }
        }

        private string __imageName;
        public string ImageName {
            get { return __imageName; }
            set { this.SetValue(ref __imageName, value); }
        }

        private ImageSource __imageSource;
        public ImageSource ImageSource {
            get { return __imageSource; }
            private set { this.SetValue(ref __imageSource, value); }
        }

        private Binary __imageData;
        public Binary ImageData {
            get { return __imageData; }
            set {
                this.SetValue(ref __imageData, value);
                this.ImageSource = this.ConverteToBitmapImage(value?.ToArray());
            }
        }

        private string __giftDescription;
        public string GiftDescription {
            get { return __giftDescription; }
            set { this.SetValue(ref __giftDescription, value); }
        }

        private string __costCurrency;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.global_txtCurrency))]
        public string CostCurrency {
            get { return __costCurrency; }
            set { this.SetValue(ref __costCurrency, value); }
        }

        private decimal? __costAmt;
        [Required(ErrorMessage = nameof(Lang.txtBirthdayGiftTotalAmt))]
        [Range(0, double.MaxValue, ErrorMessage = nameof(Lang.txtBirthdayGiftTotalAmt))]
        public decimal? CostAmt {
            get { return __costAmt; }
            set { this.SetValue(ref __costAmt, value); }
        }

        private string __contactWay;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtContactWay))]
        public string ContactWay {
            get { return __contactWay; }
            set { this.SetValue(ref __contactWay, value); }
        }

        private string __telNumber;
        public string TelNumber {
            get { return __telNumber; }
            set { this.SetValue(ref __telNumber, value); }
        }

        private string __weChatNumber;
        public string WeChatNumber {
            get { return __weChatNumber; }
            set { this.SetValue(ref __weChatNumber, value); }
        }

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

        private string __birthdaySource;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtBirthdaySource))]
        public string BirthdaySource {
            get { return __birthdaySource; }
            set { this.SetValue(ref __birthdaySource, value); }
        }

        private string __remark;
        [Required(AllowEmptyStrings = false, ErrorMessage = nameof(Lang.txtRemarkTitle))]
        public string Remark {
            get { return __remark; }
            set { this.SetValue(ref __remark, value); }
        }

        private bool __isEditabled = true;
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit;
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        #region 上傳圖片
        private string __fileName = null;
        private byte[] __imageBuffer = null;

        public void ShowGiftImgView(Type TargetType, Grid Parent) {
            Parent.Children.Add(Activator.CreateInstance(TargetType, this) as FrameworkElement);
        }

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
