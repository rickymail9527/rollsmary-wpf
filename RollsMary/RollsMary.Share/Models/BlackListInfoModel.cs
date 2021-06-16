using System.Windows.Media.Imaging;
namespace RollsMary.Share.Models {
    /// <summary>
    /// 用於記錄黑名單信息 
    /// </summary>
    public class BlackListInfoModel {
        public string BlackListInfoText { get; set; }
        public BitmapImage BlackListPhoto { get; set; }
    }
}
