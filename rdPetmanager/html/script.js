let isOpen = false;

window.addEventListener('message', function (event) {
    const menu = document.getElementById("petMenu");
    const videoBox = document.getElementById("menuVideo");

    if (event.data.action === "open") {
        document.getElementById("petname").textContent = event.data.name;
        document.querySelector(".button-container").style.opacity = "1";
        document.querySelector(".button-container").style.pointerEvents = "auto";

        const petImg = document.getElementById("petImage");
        petImg.src = `images/animals/${event.data.image}`;

        menu.classList.add("show");
        isOpen = true;

        videoBox.style.display = "block";
        videoBox.play();
    }

    if (event.data.action === "hide") {
        menu.classList.remove("show");
        isOpen = false;

        videoBox.pause();
        videoBox.style.display = "none";

        document.querySelector(".button-container").style.opacity = "0";
        document.querySelector(".button-container").style.pointerEvents = "none";
    }
});

document.addEventListener("keydown", function (e) {
    if (e.key === "Escape" && isOpen) {
        closeMenu();
    }
});

function closeMenu() {
    const menu = document.getElementById("petMenu");
    const videoBox = document.getElementById("menuVideo");

    menu.classList.remove("show");
    isOpen = false;

    document.querySelector(".button-container").style.opacity = "0";
    document.querySelector(".button-container").style.pointerEvents = "none";

    videoBox.pause();
    videoBox.style.display = "none";

    fetch(`https://${GetParentResourceName()}/close`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({})
    });
}

document.getElementById("renamePetBtn").addEventListener("click", async function() {
    fetch(`https://${GetParentResourceName()}/openRenameDialog`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({})
    });
});

document.getElementById("wakeUpBtn").addEventListener("click", function () {
    fetch(`https://${GetParentResourceName()}/wakeUpPet`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({})
    });
    closeMenu();
});

document.getElementById("sendHomeBtn").addEventListener("click", function () {
    fetch(`https://${GetParentResourceName()}/sendHomePet`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({})
    });
    closeMenu();
});

document.getElementById("dogSitBtn").addEventListener("click", function () {
    fetch(`https://${GetParentResourceName()}/toggleSitPet`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({})
    });
});

document.getElementById("MapBtn").addEventListener("click", () => {
    document.querySelector(".button-container").style.opacity = "0";
    document.querySelector(".button-container").style.pointerEvents = "none";

    fetch(`https://${GetParentResourceName()}/startPetPlacement`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
        },
        body: JSON.stringify({}),
    });

    const menu = document.getElementById("petMenu");
    const videoBox = document.getElementById("menuVideo");

    menu.classList.remove("show");
    videoBox.pause();
    videoBox.style.display = "none";
    isOpen = false;
});

document.getElementById("carBtn").addEventListener("click", function () {
    document.querySelector(".button-container").style.opacity = "0";
    document.querySelector(".button-container").style.pointerEvents = "none";

    fetch(`https://${GetParentResourceName()}/carPetAction`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({})
    });
});

document.getElementById("carryBtn").addEventListener("click", function () {
    document.querySelector(".button-container").style.opacity = "0";
    document.querySelector(".button-container").style.pointerEvents = "none";

    fetch(`https://${GetParentResourceName()}/carryPet`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({})
    });
});
