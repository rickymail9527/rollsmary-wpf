using System;

namespace RollsMary.Share.Models {

    public class FileInfoModel {
        public string FileName { get; set; }
        public DateTime CreationTimeUtc { get; set; }
        public DateTime LastAccessTimeUtc { get; set; }
        public DateTime LastWriteTimeUtc { get; set; }
    }
}