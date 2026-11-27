(() => {
  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const finePointer = window.matchMedia("(hover: hover) and (pointer: fine)").matches;

  // Scroll progress bar
  const progress = document.querySelector(".progress");
  const updateProgress = () => {
    const max = document.documentElement.scrollHeight - window.innerHeight;
    const ratio = max > 0 ? window.scrollY / max : 0;
    progress.style.transform = `scaleX(${ratio})`;
  };
  window.addEventListener("scroll", updateProgress, { passive: true });
  updateProgress();

  // Reveal blocks when their section enters the viewport.
  // The section is observed, not the .reveal child: Chrome counts a target's
  // own clip-path when computing intersection, so a fully clipped element
  // would never report as visible.
  const revealSections = document.querySelectorAll(".project, .contact");
  if ("IntersectionObserver" in window && !reduceMotion) {
    const io = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            const block = entry.target.querySelector(".reveal");
            if (block) block.classList.add("is-visible");
            io.unobserve(entry.target);
          }
        }
      },
      { threshold: 0.15 }
    );
    revealSections.forEach((el) => io.observe(el));
  } else {
    document.querySelectorAll(".reveal").forEach((el) => el.classList.add("is-visible"));
  }

  // Hero background drifts with the pointer
  const bricks = document.querySelector(".hero-bricks");
  if (finePointer && !reduceMotion && bricks) {
    window.addEventListener(
      "pointermove",
      (event) => {
        const x = (event.clientX / window.innerWidth - 0.5) * 30;
        const y = (event.clientY / window.innerHeight - 0.5) * 30;
        bricks.style.setProperty("--px", `${-x}px`);
        bricks.style.setProperty("--py", `${-y}px`);
      },
      { passive: true }
    );
  }

  // Custom cursor ring
  const cursor = document.querySelector(".cursor");
  if (finePointer && !reduceMotion && cursor) {
    window.addEventListener("pointermove", (event) => {
      cursor.style.left = `${event.clientX}px`;
      cursor.style.top = `${event.clientY}px`;
      cursor.classList.add("is-active");
    });
    document.querySelectorAll("a, button, [data-tilt]").forEach((el) => {
      el.addEventListener("pointerenter", () => cursor.classList.add("is-hover"));
      el.addEventListener("pointerleave", () => cursor.classList.remove("is-hover"));
    });
  }

  // Posters tilt toward the pointer
  if (finePointer && !reduceMotion) {
    document.querySelectorAll("[data-tilt]").forEach((zone) => {
      const card = zone.querySelector(".poster-card");
      if (!card) return;
      zone.addEventListener("pointermove", (event) => {
        const rect = zone.getBoundingClientRect();
        const px = (event.clientX - rect.left) / rect.width - 0.5;
        const py = (event.clientY - rect.top) / rect.height - 0.5;
        card.style.setProperty("--ry", `${px * 14}deg`);
        card.style.setProperty("--rx", `${-py * 14}deg`);
      });
      zone.addEventListener("pointerleave", () => {
        card.style.setProperty("--rx", "0deg");
        card.style.setProperty("--ry", "0deg");
      });
    });
  }
})();
