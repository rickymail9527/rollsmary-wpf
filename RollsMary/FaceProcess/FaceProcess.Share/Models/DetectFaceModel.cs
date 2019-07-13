namespace FaceProcess.Share.Models {

    public class DetectFaceModel {
        public byte[] image_byte_array { get; set; }
        public int max_image_size { get; set; }
        public int image_width { get; set; }
        public int image_height { get; set; }
    }
}