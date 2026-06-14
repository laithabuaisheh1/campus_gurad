// 1. الإدارة الحديثة للملحقات (Plugins) بدلاً من buildscript القديم
plugins {
    id("com.android.application") version "8.11.1" apply false
    // تحديث إصدار الكوتلن إلى إصدار مستقر وحديث متوافق مع فلاتر
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
    // استدعاء ملحق خدمات جوجل هنا بالطريقة الحديثة
    id("com.google.gms.google-services") version "4.3.15" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral() // تم تعديلها هنا لتصبح الصحيحة
    }
}

// 2. إعدادات مسار بناء المشروع (توجيه الـ Build Directory خارج مجلد أندرويد)
val newBuildDir: Directory = rootProject.layout.buildDirectory
    .dir("../../build")
    .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}