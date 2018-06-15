namespace RollsMary.Share.Models {

    /// <summary>
    /// 用於將GetAgentRemarkHistResult裏面的Binding整個行傳到Converter，只取兩個參數
    ///  Text="{Binding,Converter={StaticResource LocationCodeToTitleConverter}}"
    /// </summary>
    public class LocationCodeToTitleModel {
        public string wLocation { get; set; }
        public string wUserLineGrp { get; set; }
    }
}