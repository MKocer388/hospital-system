Feature: Hastane Randevu Sistemi
  Bir hasta olarak
  Sistemdeki müsait bir doktordan
  Randevu alabilmek istiyorum

  Scenario: Müsait Doktordan Başarılı Randevu Alma
    Given "Dr. House" adında ve "Dahiliye" branşında müsait bir doktor var
    And "Zeynep" adında bir hasta sistemde kayıtlı
    When "Zeynep", "Dr. House" için randevu talep ettiğinde
    Then Sistem randevuyu onaylamalıdır
    And "Dr. House" artık müsait görünmemelidir


