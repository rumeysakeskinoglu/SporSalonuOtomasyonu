using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;

namespace proje
{
    public partial class Form1 : Form
    {
        string baglantiAdresi = @"Server=(localdb)\MSSQLLocalDB;Database=SporSalonuDB;Integrated Security=True;";

        public Form1()
        {
            InitializeComponent();
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            // Form açıldığında boş kalabilir
        }

        private void btnKayitOl_Click(object sender, EventArgs e)
        {
            using (SqlConnection baglanti = new SqlConnection(baglantiAdresi))
            {
                SqlCommand komut = new SqlCommand("sp_UyeEkle", baglanti);
                komut.CommandType = CommandType.StoredProcedure;

                komut.Parameters.AddWithValue("@Ad", txtAd.Text.Trim());
                komut.Parameters.AddWithValue("@Soyad", txtSoyad.Text.Trim());
                komut.Parameters.AddWithValue("@Telefon", txtTelefon.Text.Trim());

                baglanti.Open();
                object yeniId = komut.ExecuteScalar();
                baglanti.Close();

                txtUyeID.Text = yeniId.ToString();
                MessageBox.Show("Kayıt başarılı! Üye ID: " + yeniId.ToString());
            }
        }

        private void btnHesapla_Click(object sender, EventArgs e)
        {
            using (SqlConnection baglanti = new SqlConnection(baglantiAdresi))
            {
                SqlCommand komut = new SqlCommand("sp_OlcumEkle", baglanti);
                komut.CommandType = CommandType.StoredProcedure;

                komut.Parameters.AddWithValue("@UyeID", Convert.ToInt32(txtUyeID.Text));
                komut.Parameters.AddWithValue("@Kilo", Convert.ToDecimal(txtKilo.Text));
                komut.Parameters.AddWithValue("@BoyCm", Convert.ToInt32(txtBoy.Text));

                baglanti.Open();
                komut.ExecuteNonQuery();
                baglanti.Close();

                MessageBox.Show("Ölçüm kaydedildi! Trigger VKİ ve antrenman önerisini otomatik hesapladı.");
                OlcumleriGetir();
            }
        }

        private void btnUyeListele_Click(object sender, EventArgs e)
        {
            using (SqlConnection baglanti = new SqlConnection(baglantiAdresi))
            {
                SqlCommand komut = new SqlCommand("sp_UyeleriListele", baglanti);
                komut.CommandType = CommandType.StoredProcedure;

                SqlDataAdapter da = new SqlDataAdapter(komut);
                DataTable dt = new DataTable();
                da.Fill(dt);

                dgvListe.DataSource = dt;
            }
        }

        private void btnOlcumListele_Click(object sender, EventArgs e)
        {
            OlcumleriGetir();
        }

        private void btnOLcumListele_Click(object sender, EventArgs e)
        {
            OlcumleriGetir();
        }

        private void OlcumleriGetir()
        {
            using (SqlConnection baglanti = new SqlConnection(baglantiAdresi))
            {
                SqlCommand komut = new SqlCommand("sp_OlcumleriListele", baglanti);
                komut.CommandType = CommandType.StoredProcedure;

                SqlDataAdapter da = new SqlDataAdapter(komut);
                DataTable dt = new DataTable();
                da.Fill(dt);

                dgvListe.DataSource = dt;
            }
        }

        private void a(object sender, EventArgs e)
        {

        }

        private void btnKayıtOl_KeyPress(object sender, KeyPressEventArgs e)
        {

        }

        private void txtTelefon_KeyPress(object sender, KeyPressEventArgs e)
        {
            if (!char.IsDigit(e.KeyChar) && !char.IsControl(e.KeyChar))
            {
                e.Handled = true; // Basılan tuşu engelle
            }
        }

        private void txtBoy_TextChanged(object sender, EventArgs e)
        {

        }
    }
}