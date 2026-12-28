tasks.register("assemble") {
    doLast {
        println("StarClan dummy assemble task executed successfully")
    }
}
tasks.register("assembleDebug") {
    dependsOn("assemble")
}
tasks.register("bundle") {
    dependsOn("assemble")
}
