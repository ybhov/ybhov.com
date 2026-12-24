<script setup lang="ts">
import golfing from './assets/golfing.jpg'
import jobs from './employment.json'

const links = [
  { name: 'GitHub', url: 'https://github.com/ybhov' },
  { name: 'LinkedIn', url: 'https://linkedin.com/in/ianhovde' },
  { name: 'X', url: 'https://twitter.com/ybhov19' }
]
</script>

<template>
  <main>
    <div class="photo">
      <img :src="golfing" alt="Ian mid-swing on a golf course" />
    </div>
    <div class="content">
      <header>
        <h1>Ian Hovde</h1>
        <p>
          Hi! I'm Ian. I like to code and watch sports. I'm a software engineer and team lead at
          Sharpen.
        </p>
      </header>
      <section>
        <h2>Where I've worked</h2>
        <ul class="jobs">
          <li v-for="job in jobs" :key="job.startDate">
            <h3>{{ job.position }}</h3>
            <p>{{ job.company }}, {{ job.startDate }} – {{ job.endDate }}</p>
          </li>
        </ul>
      </section>
      <nav aria-label="Elsewhere">
        <a v-for="link in links" :key="link.url" :href="link.url">{{ link.name }}</a>
      </nav>
    </div>
  </main>
</template>

<style scoped>
main {
  display: flex;
  min-height: 100vh;
}

.photo {
  position: relative;
  flex: 1;
}

.photo img {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: 30% 45%;
}

.content {
  flex: 1.6;
  box-sizing: border-box;
  min-width: 0;
  padding: clamp(2rem, 6vw, 5rem);
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  gap: 3.5rem;
}

h1 {
  margin: 0;
  font-size: clamp(2.75rem, 6vw, 4.75rem);
  font-weight: 600;
  line-height: 1;
  letter-spacing: -0.035em;
}

header p {
  margin: 1.25rem 0 0;
  max-width: 30rem;
  font-size: 1.375rem;
  line-height: 1.45;
  text-wrap: pretty;
}

h2 {
  margin: 0 0 0.875rem;
  color: var(--text-muted);
  font-size: 1.125rem;
  font-weight: 600;
}

.jobs {
  margin: 0;
  padding: 0;
  list-style: none;
  border-bottom: 1px solid var(--rule);
}

.jobs li {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  gap: 0.125rem 1.5rem;
  padding: 1rem 0;
  border-top: 1px solid var(--rule);
}

.jobs h3 {
  margin: 0;
  font-size: 1.125rem;
  font-weight: 600;
  line-height: 1.4;
}

.jobs p {
  margin: 0;
  color: var(--text-muted);
  line-height: 1.6;
}

nav {
  display: flex;
  flex-wrap: wrap;
  gap: 1.75rem;
}

nav a {
  padding: 0.625rem 0;
  font-size: 1.125rem;
  font-weight: 500;
  text-underline-offset: 0.3em;
}

@media (max-width: 768px) {
  main {
    flex-direction: column;
  }

  .photo {
    flex: none;
    height: 30rem;
  }
}
</style>
